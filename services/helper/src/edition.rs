//! What tells the two editions apart. `build.rs` picks one by the Core's name.

#[cfg(not(concord_edition))]
mod names {
    pub const SERVICE_NAME: &str = "MyntraHelperService";
    #[cfg(windows)]
    pub const PORT_KEY: &str = r"SYSTEM\CurrentControlSet\Services\MyntraHelperService\Runtime";
    /// `executable_name` in windows/packaging/exe/make_config.yaml.
    #[cfg(any(windows, test))]
    pub const APP_EXECUTABLE: &str = "Myntra.exe";
}

#[cfg(concord_edition)]
mod names {
    pub const SERVICE_NAME: &str = "MyntraConcordHelper";
    #[cfg(windows)]
    pub const PORT_KEY: &str = r"SYSTEM\CurrentControlSet\Services\MyntraConcordHelper\Runtime";
    #[cfg(any(windows, test))]
    pub const APP_EXECUTABLE: &str = "Myntra Concord.exe";
}

pub use names::*;
