fn main() {
    #[cfg(windows)]
    if let Err(message) = check_minimum_windows_version() {
        eprintln!("{message}");
        std::process::exit(1);
    }

    println!("Hello, world!");
}

#[cfg(any(windows, test))]
fn supports_windows_version(major: u32, minor: u32, build: u32) -> bool {
    major > 10 || (major == 10 && (minor > 0 || (minor == 0 && build >= 19_044)))
}

#[cfg(windows)]
fn check_minimum_windows_version() -> Result<(), String> {
    #[repr(C)]
    struct OsVersionInfoW {
        size: u32,
        major: u32,
        minor: u32,
        build: u32,
        platform: u32,
        service_pack: [u16; 128],
    }

    #[link(name = "ntdll")]
    unsafe extern "system" {
        #[link_name = "RtlGetVersion"]
        fn rtl_get_version(version: *mut OsVersionInfoW) -> i32;
    }

    let mut version = OsVersionInfoW {
        size: std::mem::size_of::<OsVersionInfoW>() as u32,
        major: 0,
        minor: 0,
        build: 0,
        platform: 0,
        service_pack: [0; 128],
    };
    let status = unsafe { rtl_get_version(&mut version) };
    if status != 0 {
        return Err(format!(
            "Could not determine the Windows version (NTSTATUS 0x{:08X}).",
            status as u32
        ));
    }

    if !supports_windows_version(version.major, version.minor, version.build) {
        return Err("Actinium requires Windows 10 version 21H2 (build 19044) or newer.".into());
    }

    Ok(())
}

#[cfg(test)]
mod tests {
    use super::supports_windows_version;

    #[test]
    fn rejects_windows_builds_before_21h2() {
        assert!(!supports_windows_version(10, 0, 19_043));
    }

    #[test]
    fn accepts_windows_21h2_and_newer() {
        assert!(supports_windows_version(10, 0, 19_044));
        assert!(supports_windows_version(10, 0, 22_000));
    }
}
