# Week 107 - Snowflake Cortex 検索サービス 課題解説

## 背景（海賊テーマ）

あなたは伝説の海賊船長！各地の島や海戦で集めた莫大な宝が金庫に眠っています。
しかし今や宝が多すぎて、何がどこにあるか分からなくなってきました。

**目標:** Snowflake の Cortex 検索サービスを使って、乗組員が素早く宝を探し出せる検索システムを構築する。

---

## テーブル定義

まず以下の宝コレクションテーブルを作成・データ投入します。

```sql
CREATE OR REPLACE TABLE Treasures_Collected (
    Treasure_ID INT AUTOINCREMENT,
    Treasure_Name VARCHAR(255),       -- 宝の名前
    Treasure_Type VARCHAR(255),       -- 種類（宝石・コイン・遺物など）
    Estimated_Value DECIMAL(10, 2),   -- 推定価値
    Discovery_Date DATE,              -- 発見日
    Discovery_Island VARCHAR(255)     -- 発見した島
);

INSERT INTO Treasures_Collected (Treasure_Name, Treasure_Type, Estimated_Value, Discovery_Date, Discovery_Island) VALUES
    ('Golden Chest', 'Jewels', 5000.00, '1721-04-20', 'Tortuga'),
    ('Pearl Necklace', 'Jewels', 3000.00, '1720-08-15', 'Nassau'),
    ('Silver Coins', 'Coins', 1500.00, '1722-06-01', 'Cayman'),
    ('Royal Scepter', 'Relics', 7500.00, '1723-02-25', 'Bermuda'),
    ('King''s Sapphire', 'Precious Stones', 12000.00, '1723-09-20', 'Havana'),
    ('Ancient Map', 'Artifacts', 1800.00, '1721-11-12', 'Tortuga'),
    ('Emerald Ring', 'Jewels', 2500.00, '1721-06-25', 'Nassau'),
    ('Gold Goblet', 'Relics', 3000.00, '1722-07-18', 'Cayman'),
    ('Ivory Dagger', 'Weapons', 4000.00, '1723-05-30', 'Bermuda'),
    ('Opal Necklace', 'Jewels', 13000.00, '1723-12-15', 'Havana'),
    ('Bronze Statue', 'Artifacts', 2200.00, '1722-09-01', 'Tortuga'),
    ('Diamond Earrings', 'Jewels', 4000.00, '1721-10-10', 'Nassau'),
    ('Silver Chalice', 'Relics', 2800.00, '1722-04-12', 'Cayman'),
    ('Ancient Sword', 'Weapons', 5000.00, '1723-01-05', 'Bermuda'),
    ('Ruby Pendant', 'Jewels', 15000.00, '1723-08-22', 'Havana'),
    ('Ceremonial Mask', 'Artifacts', 1900.00, '1721-03-19', 'Tortuga'),
    ('Gold Bracelets', 'Jewels', 3500.00, '1722-02-10', 'Nassau'),
    ('Platinum Coins', 'Coins', 1800.00, '1722-11-14', 'Cayman'),
    ('Sapphire Ring', 'Jewels', 8000.00, '1723-07-07', 'Bermuda'),
    ('Emerald Necklace', 'Jewels', 16000.00, '1723-11-30', 'Havana');
```

---

## やること（3ステップ）

### ステップ1: 検索インデックスの作成

`treasure_search_service` という名前の Cortex 検索サービスを作成する。
これにより宝のカタログが索引化され、高速検索が可能になる。

### ステップ2: 検索サービスの動作確認

`SNOWFLAKE.CORTEX.SEARCH_PREVIEW` 関数を使って、**種類が "Jewels"（宝石）** の宝を全件検索するプレビュークエリを実行し、サービスが正常に動いているか確認する。

### ステップ3: より絞り込んだ検索

**ナッソー島（"Nassau"）** で略奪した宝石だけを絞り込む検索クエリを実行する。
期待する結果は下記の画像を参照。

![期待する結果](./image1.webp)

---

## ポイントまとめ

| 項目 | 内容 |
|------|------|
| 使用サービス | Snowflake Cortex Search |
| 対象テーブル | `Treasures_Collected` |
| 確認クエリ1 | 種類 = `Jewels` で全件検索 |
| 確認クエリ2 | 島 = `Nassau` かつ種類 = 宝石 で絞り込み |
| 使用関数 | `SNOWFLAKE.CORTEX.SEARCH_PREVIEW` |
