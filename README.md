# dotfiles

個人 macOS 開發環境設定，也可以當作換新 Mac 的參考。clone 一次、跑一個腳本，還原完整環境。

> **不是作者本人？** 請先 fork，看過 `install.sh`、`homebrew/Brewfile`、`macos/defaults.sh` 再執行，並把下面指令裡的 `Natsusaka0505` 換成你的帳號。`install.sh` 會：
> - 從網路下載並執行 Homebrew 和 Oh My Zsh 的官方安裝腳本
> - 用 symlink 取代你現有的 `~/.zshenv`、`~/.gitconfig`、`~/.gitignore_global`、`~/.ssh/config`、`~/.config/mise/config.toml`（原檔備份成 `.bak`）
> - 修改 Finder、Dock、鍵盤等系統偏好

## 快速開始

> 從舊機搬過來的話，先看[換機前：舊機要準備的](#換機前舊機要準備的)。

### 階段一：內建的「終端機」

```bash
# 1. 安裝 Command Line Tools（提供 git）。會跳出視窗，等它裝完再繼續
xcode-select --install

# 2. 用 HTTPS clone，這時還不需要 SSH 金鑰
git clone https://github.com/Natsusaka0505/dotfiles.git ~/dotfiles

# 3. 執行安裝。途中要輸入 Mac 密碼，最後在 iTerm2 視窗按 OK 匯入配色
bash ~/dotfiles/install.sh
```

### 階段二：改開 iTerm2

第一次打開 iTerm2 時，Powerlevel10k 設定精靈會自動跳出來。先按 `q` 離開，照 [iTerm2 字體](#iterm2-字體) 設好字體（不然圖示會變亂碼），再從第 4 步開始。

```bash
# 4. 設定 Git 身分（存在 ~/.gitconfig.local，不進 repo）
git config --file ~/.gitconfig.local user.name  "你的名字"
git config --file ~/.gitconfig.local user.email "你的 email"

# 5. 設定 prompt 主題
p10k configure

# 6. 依 mise/config.toml 裝齊 Node / Python / Go / Java
mise trust ~/dotfiles/mise/config.toml
mise install

# 7. 登入 GitHub：選 GitHub.com → SSH，依提示產生並上傳金鑰
gh auth login

# 8. dotfiles 遠端改用 SSH，並測試連線
git -C ~/dotfiles remote set-url origin git@github.com:Natsusaka0505/dotfiles.git
ssh -T git@github.com
```

第 7 步選 SSH 而不是 HTTPS：選 HTTPS 時 `gh` 可能把登入設定寫進 `~/.gitconfig`，而它是連到本 repo 的 symlink，會產生沒預期的修改。

#### iTerm2 字體

prompt 和 `eza` 的圖示需要 Nerd Font。`install.sh` 已經透過 Brewfile 裝好 JetBrainsMono Nerd Font，要單獨安裝時執行：

```bash
brew install --cask font-jetbrains-mono-nerd-font
```

接著到 iTerm2 `Preferences → Profiles → Text → Font` 選 `JetBrainsMono NFM`，大小 15。`p10k configure` 如果問要不要安裝 Meslo Nerd Font，選 `n`，否則字體會被換成 Meslo。

### 階段三：手動收尾

- [ ] iTerm2 `Preferences → Profiles → Colors → Color Presets` 選 Dracula
- [ ] 登入 1Password / Raycast / Docker Desktop 等 GUI app
- [ ] 放回備份的 SSH 私鑰與 `~/.ssh/config.local`，並執行 `chmod 600 <檔案>`
- [ ] 把新機的公鑰（`~/.ssh/id_ed25519.pub`）加到自己的伺服器。**確認新機登得進去之前，不要清除舊機**
- [ ] 建立 `~/Developments`（`dev` alias 指向這裡），clone 各專案，複製沒有遠端的專案，放回 `.env` 與資料庫資料

## 目錄結構

```
dotfiles/
├── shell/zsh/         # .zshenv / .zshrc / .zprofile / aliases.zsh
├── git/               # .gitconfig / .gitignore_global
├── homebrew/Brewfile  # brew / cask / tap 清單
├── mise/config.toml   # 統一管 Node / Python / Go / Java 版本
├── ssh/config         # SSH host 設定（不含私鑰）
├── macos/defaults.sh  # Finder / Dock / 鍵盤 / 截圖等系統偏好
├── iterm2/            # Dracula color scheme（install.sh 自動匯入）
├── install.sh         # 主安裝腳本
└── README.md
```

## install.sh 做了什麼

1. 安裝 Homebrew
2. `brew bundle` 裝 Brewfile 所有套件（含 mise）
3. 安裝 Oh My Zsh、zsh-autosuggestions、zsh-syntax-highlighting、powerlevel10k
4. 在 `~/` 建立 symlink 指回 repo（原檔已存在會備份為 `.bak`）
   - 含 `~/.config/mise/config.toml`
5. 跑 `macos/defaults.sh` 套系統偏好
6. 裝 fzf shell 整合
7. 匯入 repo 內的 Dracula iTerm2 配色（檔案不見時才重新下載）

## 語言版本管理（mise）

統一用 [mise](https://mise.jdx.dev/) 管 Node / Python / Go / Java，取代以前的 nvm + pyenv。

**全域預設版本**寫在 `mise/config.toml`（symlink 到 `~/.config/mise/config.toml`），目前是：

| 語言 | 版本 |
|------|------|
| Node | `26` |
| Python | `3.12` |
| Go | `1.27` |
| Java | `temurin-25`（JDK） |

**每專案覆寫**：在專案 repo 跑 `mise use node@20`，會產生 `mise.toml`，commit 進該 repo。

**安裝目錄**：`~/.local/share/mise/installs/<語言>/<版本>/`。`JAVA_HOME` 由 mise 自動設定，`go install` 的 binary 裝在目前 Go 版本的 `bin/` 裡，換 Go 版本後要重裝。

## 換機前：舊機要準備的

- [ ] dotfiles 和各專案都 commit 並 push
- [ ] 找出不能靠 clone 搬的專案（沒有 git，或 `git remote -v` 沒有輸出），先 push 到 GitHub 或手動複製
- [ ] 備份不在 repo 裡的東西（放 1Password 或加密的外接硬碟）：
  - 仍會在本機使用的其他 SSH 私鑰（`id_ed25519` 新機會重新產生；只給 CI 用、已存在 GitHub Secrets 的也不用搬）
  - `~/.ssh/config.local`、`~/.gitconfig.local`、`~/dotfiles/.env.local`（有的話）
  - 各專案的 `.env`
  - 本機資料庫匯出檔
- [ ] 如果還在用 nvm / pyenv：先用 `nvm ls` / `pyenv versions` 抄下舊版本，到新機用 `mise install node@<舊版> python@<舊版>` 安裝

## 私人 SSH 主機

這個 repo 是公開的，伺服器 IP 和帳號不要寫進 `ssh/config`。改放在 `~/.ssh/config.local`，`ssh/config` 會用 `Include` 載入；檔案不存在時會自動略過。

```
Host my-server
  HostName <IP 或網域>
  User <帳號>
```

## 給其他人使用時

- Git 姓名和 email 設在 `~/.gitconfig.local`（快速開始第 4 步），不要寫進 `git/.gitconfig`
- 改 `ssh/config` 裡的金鑰檔名（若不是 `id_ed25519`）
- 把上面指令裡的 GitHub 帳號換成自己的

**不要 commit**：SSH 私鑰、伺服器 IP 和帳號、`.env`、token。`.gitignore` 已擋掉常見檔名，但 push 前還是要自己看過 `git diff`。

## 維護

更新 Brewfile：匯出目前狀態到暫存檔，比對後手動挑要加的項目。

```bash
brew bundle dump --force --file="/tmp/Brewfile.new"
diff "$HOME/dotfiles/homebrew/Brewfile" /tmp/Brewfile.new
```

不要直接覆蓋 `homebrew/Brewfile`：會洗掉註解和分類，也可能寫回已廢棄的 tap（例如 `homebrew/cask-fonts`），讓新機安裝中斷。

更新全域語言預設版本：編輯 `mise/config.toml` 後執行 `mise install`。

新增一個設定檔到版控：把原檔搬進 repo → 在 `install.sh` 加一行 `link`。

## 平台備註

- 本 repo 僅支援 **macOS**（Apple Silicon 優先，Intel 有 fallback）
- shell 腳本用 **LF** 行結尾。在 Windows 上編輯時請確認 editor / git `core.autocrlf=input` 沒把它們轉成 CRLF
- `install.sh` 與 `macos/defaults.sh` 在 macOS clone 後若沒執行權限：`chmod +x install.sh macos/defaults.sh`

## 授權

[MIT](LICENSE)
