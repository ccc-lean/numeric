# numeric：Lean 數值、統計與繪圖專案

專案名稱為 `numeric`，由四個子專案組成：`tensor`（陣列）、`nn`（神經網路）、`rstat`（機率統計）、`rplot`（繪圖）。

全部計算都在 Lean 內完成。各子專案都是獨立的 Lake 套件，對應資料夾與套件名稱如下：

| 套件 | 說明 | 詳細文件 |
|---|---|---|
| `tensor/` | 類似 NumPy 的多維陣列函式庫：廣播、軸向歸約、矩陣乘法 | 見下方說明 |
| `nn/` | 類似 PyTorch 的自動微分與神經網路套件，包含 Linear、Adam、小型 GPT、MNIST（MLP 與 CNN） | [`nn/README.md`](nn/README.md) |
| `rstat/` | 類似 R 的機率統計函式庫，函式名稱與參數對齊 R：描述統計、常用分佈、`t.test` | [`rstat/README.md`](rstat/README.md) |
| `rplot/` | 類似 R 基本繪圖的 SVG 繪圖函式庫：plot、lines、points、abline、hist、barplot、boxplot | [`rplot/README.md`](rplot/README.md) |

`nn` 透過 `require tensor from "../tensor"` 依賴 `tensor`，`rplot` 依賴 `rstat`，因此這些資料夾必須放在同一層。`rstat` 本身沒有依賴，可以獨立使用。

命名規則：子專案的資料夾、Lake 套件與 Lean 命名空間都不再加 `lean` 後綴，對應如下：

| 子專案 | 資料夾 / 套件 | Lean 命名空間（import 名稱） |
|---|---|---|
| 陣列 | `tensor` | `Tensor` |
| 神經網路 | `nn` | `NN` |
| 機率統計 | `rstat` | `RStat` |
| 繪圖 | `rplot` | `RPlot`（繪圖結構型別為 `Plot`） |

## 目錄結構

```
(根目錄)
├── README.md                 # 本文件
├── tensor/                  # 陣列函式庫
│   ├── lakefile.lean
│   ├── lean-toolchain        # leanprover/lean4:v4.36.0
│   ├── Tensor.lean
│   ├── Tensor/              # Core.lean、Ops.lean、Linalg.lean
│   └── Demo.lean
├── rplot/                # SVG 繪圖（R 風格 API，依賴 rstat）
│   ├── README.md
│   ├── Plot/             # Core、Render、Api
│   ├── examples/             # Demo.lean 與產生的 SVG 範例
│   └── tests/
├── rstat/                    # 機率統計（R 風格 API）
│   ├── README.md
│   ├── RStat/                # Special、Descriptive、Format、Htest
│   ├── tests/                # 與 SciPy 比對的驗證
│   └── Demo.lean
└── nn/                   # 自動微分、神經網路、範例
    ├── README.md             # nn 的完整說明與訓練結果
    ├── lakefile.lean
    ├── lean-toolchain
    ├── NN/               # 函式庫原始碼
    ├── Demo.lean             # 線性迴歸、XOR、梯度檢查
    ├── Main.lean             # 執行檔 gpt：字元級 GPT
    ├── MnistMain.lean        # 執行檔 mnist：MNIST（MLP／CNN）
    ├── input.txt             # GPT 的訓練語料
    └── data/                 # MNIST 的 IDX 資料檔
```

## 環境需求

- [elan](https://github.com/leanprover/elan)（Lean 的版本管理器）。
- Lean **4.36.0**，由各套件的 `lean-toolchain` 自動安裝，不需要手動設定。

```bash
# macOS / Linux 安裝 elan
curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh
```

安裝後重新開啟終端機，確認 `lake --version` 有輸出。

## 快速開始

```bash
cd nn
lake build                        # 編譯 nn 的函式庫（會一併編譯 tensor）；執行檔在第一次 lake exe 時自動編譯
```

`lake build` 第一次執行大約需要數分鐘。之後的修改只會重新編譯有變動的檔案。

## 各範例指令一覽

所有指令都要在 `nn/` 目錄下執行（tensor 範例除外）。

| 範例 | 指令 | 大約耗時 |
|---|---|---|
| tensor 陣列運算 | `cd tensor && lake env lean Demo.lean` | 數秒 |
| nn 自動微分與 XOR | `lake env lean Demo.lean` | 約 20 秒 |
| rstat 描述統計與 t 檢定 | `cd ../rstat && lake env lean Demo.lean` | 約 20 秒 |
| rplot 繪圖範例 | `cd ../rplot && lake env lean --run examples/Demo.lean` | 數秒 |
| 字元級 GPT | `lake exe gpt input.txt 4000` | 約 1 分鐘 |
| MNIST（MLP） | `lake exe mnist mlp 1000 60000` | 約 3 分鐘 |
| MNIST（CNN） | `lake exe mnist cnn 1000 10000` | 約 10 分鐘 |

每個範例的參數說明、預期輸出與實測的訓練結果，請見 [`nn/README.md`](nn/README.md)。

## 主要結果摘要

- **tensor**：陣列運算結果與手算一致。
- **nn 線性迴歸**：學到 `y = 2x + 1`，loss 為 0.000000。
- **nn XOR**：loss 0.000421，預測正確。
- **字元級 GPT**：4000 步後能生成以換行結束的中文短句，句型取自語料。
- **MNIST**：MLP 200 步測試準確率 86.5%；CNN 300 步測試準確率 89.6%（測試集前 1000 筆）。
- **rplot**：五種圖（散佈、折線、直方圖、長條、箱形）的 SVG 已產生並目視檢查，結構性測試 5 項全部通過。
- **rstat**：`t.test` 的 t 統計量、自由度、p 值與信賴區間，以及 pt、qt、pnorm 等分佈函數，與 SciPy 比對 77 項全部一致（相對誤差 1e-7 以內）。

以上數字是在 Linux 容器中以 Lean 4.36.0 實際執行的結果，你的機器上會略有不同。

## 已知限制

- 所有陣列運算都是樸素實作，速度遠慢於 PyTorch 或 NumPy，適合學習與小型模型。
- GPT 只有單層、單頭注意力，沒有 LayerNorm、Dropout，也沒有 batch 訓練。
- CNN 只有一層卷積，沒有 batch normalization。
- 沒有 GPU 支援。
- rstat 目前只實作 `t.test`，沒有其他檢定、隨機數產生與公式介面。

## 疑難排解

- **`no configuration file ... lakefile`**：`lake` 必須在含有 `lakefile.lean` 的 `nn/` 目錄下執行。
- **找不到 tensor**：確認 `tensor/` 與 `nn/` 位於同一層。
- **`lake exe mnist` 找不到檔案**：在 `nn/` 目錄下執行，程式以相對路徑 `data/` 讀取資料。
- **版本錯誤**：確認 `lean --version` 為 4.36.0。
- **rstat 的 `tests/run_check.sh`**：需要 `pip install scipy`。
- **`ignoring missing manifest` 警告**：不影響編譯，可以忽略。

更多內容請見 [`nn/README.md`](nn/README.md)。
