# Why claims failed in Fig. 1

- `rules.md`: the categories and the rules, committed before any verdict was read.
- `sealed.enc`: the sort of every claim that did not pass, encrypted so that nobody reads it during the author's blind audit. It is opened, and the plain
  tables replace it here, once the author's answers are exported. Claude holds the key in the audit thread.

The second pass was made by the same model with its first answers still in context, so it is weaker than the fresh second look that `rules.md` asks for.
The agreement share it gives is an upper bound.
