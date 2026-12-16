# lang-stat（言語比率表示CLI）

指定したディレクトリ配下のファイル拡張子（またはファイル名）ごとの割合を、GitHubの言語バー風にターミナルへ表示するRuby CLIツールです。

## 特徴

- **割合の可視化:** バイト数ベース（デフォルト）またはファイル数ベース（`--by-count`）で割合を計算し、バーと内訳を表示
- **除外ディレクトリ指定:** `.git` や `node_modules` などの除外対象をオプションで指定可能
- **上位件数の集約:** 表示する上位件数を `--top` で指定し、残りを `Other` に集約

## 必要環境

- Ruby（4.x 以上）
- `thor` gem

## インストール

リポジトリをクローンし、`thor` をインストールします。

```bash
git clone [https://github.com/](https://github.com/){このリポジトリ}/lang-stat.git
cd lang-stat
gem install thor
chmod +x exe/lang-stat # bin/ を使っている場合は bin/lang-stat
```

## 使い方

カレントディレクトリを集計（バイト数ベース）

```Bash
./exe/lang-stat
```

出力例：

```Plaintext
[██████████████████████████████████████████████████████▓▒▒░░·]
  .rb             58.4%  (12,340 bytes)
  .md             24.1%  (5,090 bytes)
  .yml            11.2%  (2,366 bytes)
  Other            6.3%  (1,331 bytes)
  ------------------------------------------
  Total: 21,127 bytes
```

## 対象パスを指定

```Bash
./exe/lang-stat ./app
```

## ファイル数ベースで集計

```Bash
./exe/lang-stat --by-count
```

## 表示件数を変更（例：上位5件）

```Bash
./exe/lang-stat --top 5
```

## 除外ディレクトリを指定

```Bash
./exe/lang-stat --ignore .git node_modules dist coverage
```

## ディレクトリ構成

```Plaintext
.
├── exe/
│   └── lang-stat          # CLIエントリポイント
└── lib/
    ├── lang_stat.rb       # エントリポイントから読み込まれるメインファイル
    └── lang_stat/
        ├── cli.rb         # Thorによるコマンド・オプション定義
        ├── scanner.rb     # ディレクトリ走査・集計ロジック
        └── renderer.rb    # バー・凡例の出力ロジック
```
