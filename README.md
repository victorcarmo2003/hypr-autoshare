# hypr-autoshare

Skip the Hyprland screen-share picker for the apps you choose.

> 🇧🇷 Pula o seletor de compartilhamento de tela do Hyprland para os apps que você escolher. Explicação em português [mais abaixo](#português).

On Hyprland, every time Discord, Vesktop, OBS or a browser asks to capture the screen,
`xdg-desktop-portal-hyprland` (xdph) opens `hyprland-share-picker`. `hypr-autoshare`
replaces that picker with a small script that looks at the app asking for the capture and:

- if the app is **whitelisted**, answers right away with the monitor (or window) you set up;
- otherwise, opens the normal picker, same as before.

It uses xdph's official `screencopy:custom_picker_binary` option. Nothing is patched.

## Install

Needs `hyprland`, `xdg-desktop-portal-hyprland` ≥ 1.3, `jq` and `bash`.

```bash
git clone https://github.com/victorcarmo2003/hypr-autoshare
cd hypr-autoshare
./install.sh
```

This copies the script to `~/.local/bin/hypr-autoshare`, adds a marked block to
`~/.config/hypr/xdph.conf` (backed up first) and restarts the portal.

Uninstall with `hypr-autoshare uninstall`.

## Usage

```bash
hypr-autoshare identify                       # focus the app within 5 s, prints its class / flatpak id / exe
hypr-autoshare add class:vesktop monitor      # Vesktop: share the focused monitor, no picker
hypr-autoshare add flatpak:com.obsproject.Studio monitor:DP-2
hypr-autoshare add exe:/usr/bin/obs monitor
hypr-autoshare list
hypr-autoshare remove class:vesktop
hypr-autoshare test                           # dry run against the focused window
hypr-autoshare log                            # follow the log
```

Rules live in `~/.config/hypr-autoshare/rules.conf`, first match wins:

| match | meaning |
|---|---|
| `class:<class>` | window class, as in `hyprctl clients` (case-insensitive) |
| `flatpak:<app id>` | Flatpak app id, e.g. `com.discordapp.Discord` |
| `exe:<path>` / `exe:<name>` | executable path or file name |
| `*` | everything else |

| target | shares |
|---|---|
| `monitor` | the monitor that has focus |
| `monitor:<name>` | a fixed monitor (`hyprctl monitors`) |
| `previous-window` | the window you used right before the app |
| `picker` | nothing automatic: shows the normal picker |

## How the app is detected

xdph does not tell the picker which app made the request. You just clicked "share" in that app,
so `hypr-autoshare` uses the **focused window** (`hyprctl activewindow`), and reads its
Flatpak id from `/proc/<pid>/cgroup` and its executable from `/proc/<pid>/exe`.
If you trigger a capture from an app without focusing it, its rule won't match and you get the normal picker.

## Limits

On Wayland, apps cannot list or pick screens themselves: the portal decides what gets shared.
So Discord's own "Screens / Applications" tabs can't drive the choice; the rule you set here does.
OBS keeps its choice anyway: every automatic answer allows a restore token, so its
"Screen Capture (PipeWire)" source is not asked again after a restart.

## License

MIT

---

## Português

No Hyprland, todo app que pede captura de tela (Discord, Vesktop, OBS, navegador) passa pelo
`xdg-desktop-portal-hyprland`, que abre o `hyprland-share-picker`. O `hypr-autoshare` entra no
lugar desse seletor: se o app que pediu está na whitelist, ele responde sozinho com o monitor
(ou janela) configurado; se não está, abre o seletor normal.

### Instalar

```bash
git clone https://github.com/victorcarmo2003/hypr-autoshare
cd hypr-autoshare
./install.sh
```

### Descobrir o que colocar na whitelist

Rode `hypr-autoshare identify`, clique no app em até 5 segundos e ele mostra:

```
class  : vesktop
flatpak: (not a flatpak)
exe    : /opt/vesktop/vesktop
```

e os comandos prontos para colar. Qualquer um dos três serve:

- **App instalado pelo pacman/AUR**: use `class:` (mais simples) ou `exe:` com o caminho,
  ex.: `hypr-autoshare add exe:/usr/bin/obs monitor`. Para achar o caminho: `which obs`.
- **App Flatpak** (instalado pela loja/gerenciador de pacotes Flatpak): use o id do app,
  ex.: `hypr-autoshare add flatpak:com.obsproject.Studio monitor`.
  Para ver os ids: `flatpak list --app --columns=name,application`.

### Alvos

- `monitor` – o monitor em foco
- `monitor:DP-2` – sempre esse monitor (nomes em `hyprctl monitors`)
- `previous-window` – a janela que você estava usando antes do app
- `picker` – mostra o seletor normal

### Limitação

No Wayland o app não consegue escolher a tela sozinho: quem escolhe é o portal. Então as abas
"Telas / Aplicativos" do Discord não mandam na escolha, a regra daqui é que manda.
