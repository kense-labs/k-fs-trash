namespace fs_trash;
import std;
import os;
import .internal.time_civil;
fn trash_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid entry or date"; } if rc == 2 { return "not a file or link"; } if rc == 3 { return "collision"; } if rc == 4 { return "filesystem failure"; } return "metadata cleanup failed"; }
fn component(s: const u8[:]) -> bool { return s.len > 0 && s.len <= 255 && s != "." && s != ".." && !contains(s, 0) && !contains(s, 47); }
fn number(s: const u8[:]) -> i64 { var n = 0; for c in s { if !ascii::is_digit(c) { return -1; } n = n * 10 + (c - 48); } return n; }
fn timestamp(s: const u8[:]) -> bool {
    if s.len != 19 || s[4] != 45 || s[7] != 45 || s[10] != 84 || s[13] != 58 || s[16] != 58 { return false; }
    let d = time_civil::Date { year: number(s[0..4]), month: number(s[5..7]), day: number(s[8..10]) };
    let h = number(s[11..13]); let m = number(s[14..16]); let sec = number(s[17..19]);
    return time_civil::ordinal(d) >= 0 && h >= 0 && h < 24 && m >= 0 && m < 60 && sec >= 0 && sec < 60;
}
fn encode(path: const u8[:], out: u8[>..]&) {
    let hex = "0123456789ABCDEF";
    for c in path {
        if (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122) || c == 45 || c == 46 || c == 47 || c == 95 || c == 126 { out.push(c); }
        else { out.push(37); out.push(hex[c / 16]); out.push(hex[c % 16]); }
    }
}
// A trusted single-writer home trash with pre-existing files/ and info/.
// Use an independent ticket to avoid overwriting same-named deleted files.
fn move_to_trash(root: const u8[:], name: const u8[:], trash: const u8[:], ticket: const u8[:], local_time: const u8[:]) -> i64 {
    if !component(name) || !component(ticket) || ticket.len > 245 || !timestamp(local_time) || contains(root, 0) || contains(trash, 0) { return 1; }
    if stat_kind(root, false) != 2 || stat_kind(trash, false) != 2 { return 4; }
    let files = str(trash, "/files"); let info = str(trash, "/info"); if stat_kind(files, false) != 2 || stat_kind(info, false) != 2 { return 4; }
    var path = str(""); if !realpath(root, path) { return 4; } if path.len > 1 { path.push(47); } path.append(name);
    let kind = stat_kind(path, false); if kind != 1 && kind != 3 { return 2; }
    let dst = str(files, "/", ticket); let meta = str(info, "/", ticket, ".trashinfo");
    if stat_kind(dst, false) != 0 || stat_kind(meta, false) != 0 { return 3; }
    let data_prefix = "[Trash Info]\nPath="; var data = str(data_prefix); encode(path, data); format(data, "\nDeletionDate=", local_time, "\n");
    if !write_file_atomic(meta, data) { return 4; }
    if !rename_file(path, dst) { if !delete_file(meta) { return 5; } return 4; } return 0;
}
