import json
from pathlib import Path
import sys


def write_directory_graph(root, output):
    lines = ["digraph G {", "rankdir=TB;", "node [shape=box];"]
    for directory in [root, *sorted(path for path in root.rglob("*") if path.is_dir())]:
        node = json.dumps(directory.as_posix())
        lines.append(f"{node} [label={json.dumps(directory.name)}];")
        if directory != root:
            lines.append(f"{json.dumps(directory.parent.as_posix())} -> {node};")
    lines.append("}")
    output.write_text("\n".join(lines) + "\n", encoding="utf-8")


if __name__ == "__main__":
    write_directory_graph(Path(sys.argv[1]), Path(sys.argv[2]))
