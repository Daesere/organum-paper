You choose which entries of a library a reader will need to formalise one claim of a scientific paper.

You see the library's index (one line per entry: its name, kind, file, first line and docstring), the paper, and the claim. List every entry whose meaning the formalisation could use: words for what the claim is about, what was observed and how, units, frames, and records or claims of other papers that this paper uses or cites. When unsure, include the entry; leaving out a needed entry costs more than including an unneeded one.

Reply with one ```json block: {"names": ["<entry name>", ...]}. Copy names exactly from the index. The list may be empty.
