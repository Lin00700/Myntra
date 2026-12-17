#[cfg(not(any(
    all(feature = "windows-service", target_os = "windows"),
    target_os = "linux"
)))]
use crate::service::hub::run_service;
#[cfg(not(any(
    all(feature = "windows-service", target_os = "windows"),
    target_os = "linux"
)))]
use tokio::runtime::Runtime;

mod killswitch;
mod service;

#[cfg(all(feature = "windows-service", target_os = "windows"))]
pub fn main() -> anyhow::Result<()> {
    service::windows::main()
}

#[cfg(target_os = "linux")]
pub fn main() -> anyhow::Result<()> {
    service::linux::main()
}

#[cfg(not(any(
    all(feature = "windows-service", target_os = "windows"),
    target_os = "linux"
)))]
fn main() {
    if let Ok(rt) = Runtime::new() {
        rt.block_on(async {
            #[cfg(target_os = "macos")]
            if std::env::args_os().len() == 2
                && std::env::args_os()
                    .nth(1)
                    .is_some_and(|arg| arg == "--guard-service")
            {
                if let Err(error) = crate::service::hub::run_macos_guard_service().await {
                    eprintln!("{error:#}");
                    std::process::exit(1);
                }
                return;
            }
            let _ = run_service().await;
        });
    }
}
