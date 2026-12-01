# 交接文件：GTA VCS（PSP）recomp 當 CPU、PPSSPP 當系統層＋圖形層（2026-12-02）

給接手的 AI：請**完整讀完再動手**。用戶用繁體中文溝通，回答用中文。用戶網絡在美國，不要建議中國鏡像。
做法和 GTA LCS 的 pphle 版完全相同，遇到問題**先照抄 LCS 的做法**（`~/r36s/lcs/HANDOFF-pphle.md`），不要自己另做一套診斷工具。

## 1. 現況

| 項目 | 狀態 |
|---|---|
| 電腦（x86） | 可玩：片頭影片、選單、遊戲、聲音、鍵鼠/手把、寬螢幕，**用戶已確認正確**（2026-12-02） |
| R36S | 進行中（見第 6 節） |

## 2. 目錄（本機）

| 路徑 | 內容 |
|---|---|
| `~/r36s/vcs-psp/` | 本 repo 的工作目錄（Polarrrris/vcs-ppgpu，私人） |
| `~/r36s/vcs-psp/PSPRecomp/` | PSPRecomp clone，本地分支 `pphle`（`4fa701a` 框架 hook、`2163e8d` VCS）。改完要重新產生 `patches/psprecomp-vcs.patch`：`git -C PSPRecomp diff f6e7d41 pphle > patches/psprecomp-vcs.patch` |
| `~/r36s/vcs-psp/iso/ULUS10160.iso` | 從 `~/Downloads/Grand Theft Auto - Vice City Stories (USA) (1).chd` 解出（v1.03） |
| `~/r36s/recomp-ppsspp-bridge/` | 橋接層 repo 的工作目錄（LCS 也用它；`~/r36s/lcs/ppgpu`、`~/r36s/lcs/ppsspp` 是指向它的 symlink） |
| `pcgame-hle/` | PC 啟動腳本與 ini；`memstick/`（存檔）與 log 不進 repo |

## 3. 架構

- PPSSPP 從 ISO 開機，載入 GTA3 到 0x08804000（= 生成碼的 load_base），進入點 0x08B549D8 對上生成碼。
- `profiles/vcs/host/main_pphle.cpp`：註冊生成碼＋native 快速路徑（碰撞、VFPU）；選項照 LCS：`ge_async`（列表規則同 LCS：RAM 列表、或與上一個相同位址的 VRAM 列表同步）、`native_video`、`shader_cache`、`tex_rehash_frames=10`。
- **沒有用**原 profile 的 `vcs_profile.cpp`（226 個 HLE、DX12、音效、media decoder）。原 profile 的 7 個函式替換也不裝（LCS 也不裝；sprintf/path_hash 生成碼本身就有；raw_deflate_fast 載入時主機在閒等，加了沒用）。
- 生成碼會呼叫的 `vcs::` 函式（相機右搖桿/滑鼠、車輛油門煞車、設定、寬螢幕）由 `vcs_config.cpp`、`vcs_camera_input.cpp`、`vcs_vehicle_input.cpp` 提供；輸入來源 `vcs_sdl_input.cpp`（Win32 版 `display_window.cpp` 的鍵位原樣搬到 SDL）。
- 寬螢幕：生成碼裡有 ThirteenAG 的寬螢幕修正，比例取自 `resolve_display_surface_dimensions`。Linux 上 Desktop 模式原本退回 ini 的 Width/Height → 新增 `vcs::set_desktop_surface_dimensions`（main 用 SDL 桌面大小設定），輸出用 `pphle::set_display_aspect` 同比例。用戶螢幕 1920x1200 → stretch 0.9。

## 4. 已解決

- 片頭卡頓：光碟的 `MPEG.PRX` 在直譯器裡跑（片頭約 1.4 億條指令）→ `native_video`。剩下的載入畫面慢幀是遊戲自己（emu 時間與實際時間 1:1，pacing sleep 85–90%）。

## 5. 建置（PC）

見 README。`ninja -C PSPRecomp/out/x86-hle VCSNativeHLE`，全編約 13 分鐘。

## 6. R36S

（見下方更新）
