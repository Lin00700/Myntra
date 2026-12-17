use crate::service::hub::log_message;

use anyhow::{Context, Result};
use std::fs;
use std::future::Future;
use std::io::Error;
use std::os::unix::fs::PermissionsExt;
use std::path::Path;
use std::pin::Pin;
use std::task::{Context as TaskContext, Poll};
use std::time::Duration;
use tokio::net::{UnixListener, UnixStream};
use tokio::time::Sleep;
use tokio_stream::Stream;

const ACCEPT_RETRY_DELAY: Duration = Duration::from_secs(1);

/// Connections are filtered by peer credential rather than by the socket mode
/// alone: a supplementary group membership is enough to reach a `0660` socket,
/// and only the installing user may drive a Core that runs as root.
pub(super) struct AuthorizedIncoming {
    listener: UnixListener,
    owner_uid: u32,
    admit: fn(&UnixStream) -> bool,
    retry: Option<Pin<Box<Sleep>>>,
}

impl AuthorizedIncoming {
    pub(super) fn bind(
        path: &Path,
        mode: u32,
        owner_uid: u32,
        admit: fn(&UnixStream) -> bool,
    ) -> Result<Self> {
        if path.exists() {
            fs::remove_file(path).with_context(|| format!("remove stale {}", path.display()))?;
        }
        let listener =
            UnixListener::bind(path).with_context(|| format!("bind {}", path.display()))?;
        fs::set_permissions(path, fs::Permissions::from_mode(mode))
            .with_context(|| format!("secure {}", path.display()))?;
        Ok(Self {
            listener,
            owner_uid,
            admit,
            retry: None,
        })
    }
}

fn is_authorized_peer(stream: &UnixStream, owner_uid: u32, admit: fn(&UnixStream) -> bool) -> bool {
    matches!(stream.peer_cred(), Ok(credentials) if credentials.uid() == owner_uid) && admit(stream)
}

impl Stream for AuthorizedIncoming {
    type Item = Result<UnixStream, Error>;

    /// hyper ends the whole server on the first accept error it is handed, so
    /// resource exhaustion is logged and retried after a pause instead.
    fn poll_next(
        mut self: Pin<&mut Self>,
        context: &mut TaskContext<'_>,
    ) -> Poll<Option<Self::Item>> {
        loop {
            if let Some(retry) = self.retry.as_mut() {
                match retry.as_mut().poll(context) {
                    Poll::Ready(()) => self.retry = None,
                    Poll::Pending => return Poll::Pending,
                }
            }
            match self.listener.poll_accept(context) {
                Poll::Ready(Ok((stream, _))) => {
                    if is_authorized_peer(&stream, self.owner_uid, self.admit) {
                        return Poll::Ready(Some(Ok(stream)));
                    }
                }
                Poll::Ready(Err(error)) => {
                    log_message(format!("Helper could not accept a connection: {error}"));
                    self.retry = Some(Box::pin(tokio::time::sleep(ACCEPT_RETRY_DELAY)));
                }
                Poll::Pending => return Poll::Pending,
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn only_the_owner_is_an_authorized_peer() {
        let (stream, _other) = UnixStream::pair().unwrap();
        let uid = stream.peer_cred().unwrap().uid();

        assert!(is_authorized_peer(&stream, uid, |_| true));
        assert!(!is_authorized_peer(&stream, uid.wrapping_add(1), |_| true));
        assert!(!is_authorized_peer(&stream, uid, |_| false));
    }
}
