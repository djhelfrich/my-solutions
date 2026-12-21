# make commands

### Run an agent-repo verb
```bash
make <VERB>
```
`VERB` is one of `setup`, `lint`, `test`, `eval`, `run`. Same in every repo built from the agent template. `make` alone prints help.

### Add a language starter to the template
```bash
cp -R <TEMPLATE_DIR>/starters/<LANG>/. <PROJECT_DIR>/
```
Copies `starter.mk` and the language config to the repo root. Without `starter.mk`, every verb prints "No starter installed" and exits 1.
