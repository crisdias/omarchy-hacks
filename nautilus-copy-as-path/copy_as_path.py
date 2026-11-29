import subprocess

from gi import require_version

require_version("Nautilus", "4.1")
from gi.repository import GObject, Nautilus


class CopyAsPath(GObject.GObject, Nautilus.MenuProvider):
    def get_file_items(self, *args):
        files = args[0] if len(args) == 1 else args[1]
        paths = []
        for file in files:
            location = file.get_location()
            path = location.get_path() if location else None
            if path is None:
                return []
            paths.append(path)
        if not paths:
            return []
        item = Nautilus.MenuItem(
            name="CopyAsPath::copy_as_path",
            label="Copy as Path",
            tip="Copy the full path of the selected items",
        )
        item.connect("activate", self.copy_paths, paths)
        return [item]

    def copy_paths(self, _item, paths):
        subprocess.Popen(["wl-copy", "--", "\n".join(f'"{path}"' for path in paths)])
