import Foundation

/// The trust checks of 6.5 for the Stint and KB write command paths: absolute, links resolved,
/// a regular file owned by the user and not writable by others; its folders not writable by
/// others (a folder with the sticky bit, such as /tmp, counts as safe).
public enum CommandTrust {
    public enum Verdict: Equatable { case trusted, missing, notTrusted }

    public static func check(_ path: String) -> Verdict {
        guard path.hasPrefix("/") else { return .notTrusted }
        let fm = FileManager.default
        guard fm.fileExists(atPath: path) else { return .missing }
        let resolved = URL(fileURLWithPath: path).resolvingSymlinksInPath().path
        var st = stat()
        guard stat(resolved, &st) == 0 else { return .missing }
        guard (st.st_mode & S_IFMT) == S_IFREG else { return .notTrusted }
        guard st.st_uid == getuid() else { return .notTrusted }
        guard st.st_mode & (S_IWGRP | S_IWOTH) == 0 else { return .notTrusted }
        var folder = (resolved as NSString).deletingLastPathComponent
        while !folder.isEmpty {
            var fs = stat()
            if stat(folder, &fs) == 0 {
                let writableByOthers = fs.st_mode & S_IWOTH != 0 || (fs.st_mode & S_IWGRP != 0 && fs.st_uid != getuid())
                if writableByOthers && fs.st_mode & S_ISVTX == 0 { return .notTrusted }
            }
            if folder == "/" { break }
            folder = (folder as NSString).deletingLastPathComponent
        }
        return .trusted
    }
}
