import std;
import fs_trash from "..";
import os;
fn main() {
    let root = str("trash-", random_seed()); let f = str(root, "/files"); let i = str(root, "/info"); assert(make_dir(root) && make_dir(f) && make_dir(i));
    let name = "file %"; let file = str(root, "/", name); let dest = str(f, "/x"); let meta = str(i, "/x.trashinfo"); let stamp = "2024-02-29T12:00:01";
    assert(write_file(file, "") && fs_trash::move_to_trash(root, name, root, "x", stamp) == 0 && stat_kind(file, false) == 0 && stat_size(dest, false) == 0);
    var data = str(""); var path = str(""); assert(realpath(root, path) && read_file(meta, data)); var encoded = str(""); fs_trash::encode(path, encoded); let expected = str("[Trash Info]\nPath=", encoded, "/file%20%25\nDeletionDate=", stamp, "\n"); assert(data[..] == expected[..]);
    assert(symlink("files/x", file) && fs_trash::trash_diagnostic(fs_trash::move_to_trash(root, name, root, "x", stamp)) == "collision" && stat_kind(file, false) == 3);
    assert(delete_file(dest) && delete_file(meta));
    if getuid() != 0 { assert(chmod(f, 365)); let rc = fs_trash::move_to_trash(root, name, root, "x", stamp); assert(chmod(f, 448) && rc == 4 && stat_kind(meta, false) == 0 && stat_kind(file, false) == 3); }
    assert(fs_trash::move_to_trash(root, name, root, "x", stamp) == 0 && stat_kind(dest, false) == 3 && delete_file(dest) && delete_file(meta));
    assert(delete_dir(f) && delete_dir(i) && delete_dir(root)); print("E2E OK");
}
