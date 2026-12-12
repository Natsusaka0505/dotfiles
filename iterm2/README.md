# iTerm2 Color Scheme

Dracula `.itermcolors` 檔已放在這個目錄，`install.sh` 會用 `open` 匯入。檔案不見時，`install.sh` 會先用 `curl` 重新下載。

## 重新下載

```bash
curl -o ~/dotfiles/iterm2/Dracula.itermcolors \
  https://raw.githubusercontent.com/dracula/iterm/master/Dracula.itermcolors
```

或從官網 <https://draculatheme.com/iterm> 下載後覆蓋這個目錄裡的檔案。

## 手動匯入 iTerm2

```bash
open ~/dotfiles/iterm2/Dracula.itermcolors
```

iTerm2 會跳出確認視窗，點 OK。接著到 `Preferences → Profiles → Colors → Color Presets...` 選 `Dracula` 套用。
