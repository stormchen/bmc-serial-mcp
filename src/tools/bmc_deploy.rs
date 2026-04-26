use std::path::{Path, PathBuf};

pub const TFTP_ROOT: &str = r"C:\Program Files\Tftpd64";

/// Copy a file into the TFTP server root directory.
/// Returns the bare filename (no directory) on success.
pub fn copy_to_tftp(file_path: &str) -> Result<String, String> {
    let src = Path::new(file_path);
    let filename = src
        .file_name()
        .ok_or_else(|| format!("Cannot derive filename from path: {}", file_path))?
        .to_string_lossy()
        .into_owned();

    let dst = PathBuf::from(TFTP_ROOT).join(&filename);

    std::fs::copy(src, &dst).map_err(|e| {
        format!(
            "Failed to copy '{}' to '{}': {}",
            file_path,
            dst.display(),
            e
        )
    })?;

    Ok(filename)
}

/// Build the tftp download command to send over the serial console.
pub fn build_tftp_cmd(filename: &str, server_ip: &str) -> String {
    format!("tftp -g -r {} {}\r\n", filename, server_ip)
}
