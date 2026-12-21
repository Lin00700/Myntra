pub mod hub;
#[cfg(any(all(feature = "windows-service", target_os = "windows"), test))]
pub mod image_access;
#[cfg(target_os = "linux")]
pub mod linux;
#[cfg(any(all(target_os = "linux", concord_edition), test))]
pub mod linux_updater;
#[cfg(target_os = "macos")]
pub mod macos;
#[cfg(any(all(feature = "windows-service", target_os = "windows"), test))]
pub mod owner;
#[cfg(all(feature = "windows-service", target_os = "windows"))]
pub mod peer;
#[cfg(unix)]
mod unix;
#[cfg_attr(not(windows), allow(dead_code))]
pub mod update;
#[cfg(all(feature = "windows-service", target_os = "windows"))]
#[cfg_attr(concord_edition, allow(dead_code))]
pub mod updater;
#[cfg(all(feature = "windows-service", target_os = "windows"))]
pub mod windows;
