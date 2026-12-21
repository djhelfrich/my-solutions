# terminal commands

### Start an agent project from the template
```bash
rsync -a --exclude starters <TEMPLATE_DIR>/ <PROJECT_DIR>/ && cp -R <TEMPLATE_DIR>/starters/<LANG>/. <PROJECT_DIR>/ && cd <PROJECT_DIR> && git init
```
Copies the template without `starters/`, applies one language starter, starts a repo with no remote. Run `make lint test` after.

### Start a local git repo, no remote
```bash
git init
```
Creates `.git` in the current folder. Nothing leaves the machine until a remote is added.
