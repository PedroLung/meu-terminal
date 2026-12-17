# meu-terminal 🌵

O meu terminal Ubuntu num comando só: tema **Cacto** verde jade, zsh com
autocompletar e sugestões, prompt com git e Kubernetes, e um cactinho de
espinhos pretos te recebendo toda vez que você abre o terminal.

![O terminal com o cacto, as informações do sistema e o prompt](docs/screenshot.png)

## O que tem de bom aqui

- **Tema Cacto.** Fundo verde-escuro quase preto, texto claro e destaques em
  verde jade (`#4FBF8B`). É confortável pra passar horas olhando e as 16 cores
  combinam entre si, então `git diff`, `ls` e erros continuam fáceis de ler.
- **Cacto na abertura.** Ao abrir o terminal, o [fastfetch](https://github.com/fastfetch-cli/fastfetch)
  mostra o cacto com sistema, kernel, shell, uptime, CPU, RAM, swap e disco,
  estes três com barrinha de uso.
- **Prompt que mostra o que importa e só isso:**
  - a pasta atual, em verde;
  - a branch do git, com `●` vermelho quando há mudanças não salvas e `+` verde
    quando há mudanças no stage;
  - a operação em andamento, tipo `(rebase)` ou `(merge)`;
  - a seta `»` fica **verde** se o último comando deu certo e **vermelha** se deu erro;
  - à direita, o contexto atual do Kubernetes (`k8s: meu-cluster`), quando houver.
- **Sugestões enquanto você digita.** O zsh sugere em cinza o resto do comando,
  com base no seu histórico. Aperte `→` pra aceitar.
- **Cores nos comandos.** Comando que existe fica verde e comando digitado
  errado fica vermelho, antes mesmo de apertar Enter.
- **Tab inteligente.** Abre um menu navegável com as setas, ignora
  maiúsculas/minúsculas e completa também `kubectl`, `terraform` e `gh` quando
  estão instalados.
- **Busca com fzf.** `Ctrl+R` busca no histórico e `Ctrl+T` busca arquivos,
  ambos com busca aproximada (fuzzy).
- **Histórico grande e compartilhado.** Guarda 50 mil comandos, sem repetidos,
  e o que você digita numa aba aparece nas outras.
- **`ls` bonito.** Com o [eza](https://github.com/eza-community/eza), as pastas
  aparecem primeiro e o `ll` mostra o status do git de cada arquivo.
- **Funciona no bash também.** Se alguém abrir o `bash`, o prompt e o cacto
  aparecem lá igual.
- **Tema pro Claude Code.** Se você usa o [Claude Code](https://claude.com/claude-code),
  ele também fica verde em vez de laranja.

### Atalhos (aliases)

| Atalho | Faz | | Atalho | Faz |
|---|---|---|---|---|
| `ll` | lista tudo com detalhes e git | | `gst` | `git status` |
| `la` | lista com ocultos | | `gga` | `git add .` |
| `lt` | árvore de 2 níveis | | `gcm "msg"` | `git commit -m` |
| `..` `...` `....` | sobe 1, 2 ou 3 pastas | | `gp` | `git push` |
| `c` | limpa a tela | | `gl` | log do git em gráfico |
| `reload` | recarrega o zsh | | `k` / `kgp` | `kubectl` / `kubectl get pods` |
| `meuip` | mostra seu IP público | | `d` / `dps` / `dc` | `docker` / `docker ps` / `docker compose` |
| `python` / `pip` | `python3` / `pip3` | | `tf` | `terraform` |
| `claudinho` | abre o Claude Code | | | |

Também dá pra entrar numa pasta digitando só o nome dela, sem `cd`.

## Requisitos

- **Ubuntu 22.04 ou mais novo.** Foi testado no 22.04, no 24.04 e no 26.04. Funciona
  no Ubuntu normal e no Ubuntu do **WSL** (Windows), e deve funcionar em
  derivados como Linux Mint e Pop!_OS.
- **Senha do `sudo`**, pra instalar os pacotes e trocar o shell padrão.
- **Internet**, pra baixar os pacotes.
- **git**, só pra clonar o repositório: `sudo apt install git`.
- Um terminal com **cores de 24 bits** (truecolor). O Windows Terminal, o
  GNOME Terminal (o padrão do Ubuntu), o Kitty, o Alacritty e o WezTerm servem.
  O console antigo do Windows (conhost) não serve.

O resto o instalador baixa sozinho.

## Instalação

```bash
git clone https://github.com/PedroLung/meu-terminal.git
cd meu-terminal
./install.sh
```

Quando terminar, **feche o terminal e abra de novo**. Se você usa o Claude Code,
digite `/theme` dentro dele e escolha **Cacto**.

> ⚠️ O instalador **substitui o seu `~/.zshrc`** (e a config do fastfetch).
> Os arquivos antigos não se perdem: vão pra
> `~/.config/meu-terminal/backups/<data-e-hora>/`. Se você já tinha um `.zshrc`
> seu, depois pode copiar de lá o que quiser manter.

### O que o `install.sh` faz, passo a passo

1. **Instala os pacotes** pelo `apt`: `zsh`, `git`, `curl`, `python3`,
   `zsh-autosuggestions`, `zsh-syntax-highlighting`, `fzf`, `eza` e
   `fastfetch`. No Ubuntu 24.04 e anteriores o fastfetch não existe no apt,
   então ele baixa o `.deb` oficial do GitHub. Se o `eza` não existir na sua
   versão, ele usa o `ls` normal colorido.
2. **Copia as configurações**, guardando backup do que já existia:

   | Arquivo do repo | Vai para |
   |---|---|
   | `config/zshrc` | `~/.zshrc` |
   | `config/fastfetch.jsonc` | `~/.config/fastfetch/config.jsonc` |
   | `config/cozy.bash` | `~/.config/cozy/cozy.bash` (e liga no `~/.bashrc`) |
   | `config/claude-theme-cacto.json` | `~/.claude/themes/cacto.json` |

3. **Deixa o zsh como shell padrão** (`chsh`).
4. **Aplica as cores Cacto no terminal:**
   - **WSL:** adiciona o esquema "Cacto" no `settings.json` do Windows
     Terminal e liga ele no perfil da sua distro, com cursor em barra, fonte
     14 semi-negrito e um respiro nas bordas. Faz backup do `settings.json` antes.
   - **Ubuntu com GNOME Terminal:** cria um perfil "Cacto" e deixa ele como padrão.
   - **Outro terminal:** avisa, e você põe as cores na mão (veja abaixo).

Pode rodar o `install.sh` quantas vezes quiser. Ele não duplica nada, e é
assim que se atualiza: `git pull` e `./install.sh` de novo.

### Opções

| Opção | Pra quê |
|---|---|
| `--sem-pacotes` | Não instala nada pelo apt, só copia as configs. |
| `--sem-shell` | Não troca o shell padrão pro zsh. |
| `--sem-cores` | Não mexe nas cores do Windows Terminal / GNOME Terminal. |

Exemplo: `./install.sh --sem-cores`

## Cores em outros terminais

Todas as cores estão em [`config/cacto-colors.json`](config/cacto-colors.json).
Pra um terminal que o instalador não conhece, copie de lá os valores:

| | Normal | Brilhante |
|---|---|---|
| Fundo / texto | `#161C19` / `#DDE5DA` | |
| Cursor / seleção | `#4FBF8B` / `#2E4A3D` | |
| black | `#28312C` | `#64716A` |
| red | `#D9685F` | `#EC8175` |
| green | `#6FBF8F` | `#8FD9A8` |
| yellow | `#D8BE7A` | `#E8D291` |
| blue | `#7FA3A0` | `#9BBFBC` |
| purple | `#B59AAE` | `#CDB1C5` |
| cyan | `#72C2B0` | `#95DCCB` |
| white | `#C3CCC0` | `#F1F6EE` |

## Personalizando

- **Atalhos e variáveis:** edite o `config/zshrc` e rode `./install.sh --sem-pacotes`.
  Isso já põe a versão nova no `~/.zshrc`.
- **O cacto:** fica no campo `logo.source` do `config/fastfetch.jsonc`. `$1` é o
  verde do cacto, `$2` são os espinhos (preto em fundo verde) e `$3` o vaso.
- **Não quero o cacto toda hora:** apague a linha do `fastfetch` no fim do `~/.zshrc`.

## Desfazendo

1. Copie de volta os arquivos de `~/.config/meu-terminal/backups/<data-e-hora>/`.
2. Volte pro bash: `chsh -s /bin/bash`.
3. Apague a linha `cozy.bash` do `~/.bashrc`.
4. No Windows Terminal ou GNOME Terminal, escolha outro esquema de cores nas
   configurações do perfil.

## Problemas comuns

- **Os desenhos aparecem como quadrados ou pontos de interrogação:** a fonte do
  terminal não tem os caracteres de bloco. Use uma fonte monoespaçada moderna,
  como Cascadia Mono, JetBrains Mono, Ubuntu Mono ou DejaVu Sans Mono.
- **Cores estranhas ou desbotadas:** o terminal não tem truecolor (veja os requisitos).
- **Continua abrindo no bash:** saia da sessão e entre de novo. No WSL, rode
  `wsl --shutdown` no PowerShell e abra de novo.

## Licença

[MIT](LICENSE) © 2026 PedroLung
