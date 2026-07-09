USE DATABASE ***;
USE SCHEMA "frostfriday-week107";

CREATE OR REPLACE TABLE Treasures_Collected (
    Treasure_ID INT AUTOINCREMENT,
    Treasure_Name VARCHAR(255),
    Treasure_Type VARCHAR(255),
    Estimated_Value DECIMAL(10, 2),
    Discovery_Date DATE,
    Discovery_Island VARCHAR(255)
);

INSERT INTO Treasures_Collected (Treasure_Name, Treasure_Type, Estimated_Value, Discovery_Date, Discovery_Island) VALUES
    ('Golden Chest', 'Jewels', 5000.00, '1721-04-20', 'Tortuga'),
    ('Pearl Necklace', 'Jewels', 3000.00, '1720-08-15', 'Nassau'),
    ('Silver Coins', 'Coins', 1500.00, '1722-06-01', 'Cayman'),
    ('Royal Scepter', 'Relics', 7500.00, '1723-02-25', 'Bermuda'),
    ('King’s Sapphire', 'Precious Stones', 12000.00, '1723-09-20', 'Havana'),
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

select * from Treasures_Collected;

-- ① Cortex Search Service の作成
-- 新サービス作成（Treasure_Type と Treasure_Name 両方をインデックス化）
CREATE OR REPLACE CORTEX SEARCH SERVICE treasure_search_service
  TEXT INDEXES Treasure_Type, Treasure_Name
  VECTOR INDEXES Treasure_Type (model='snowflake-arctic-embed-m-v1.5'),
                 Treasure_Name (model='snowflake-arctic-embed-m-v1.5')
  ATTRIBUTES Estimated_Value, Discovery_Date, Discovery_Island
  WAREHOUSE = COMPUTE_WH
  TARGET_LAG = '10 days'
  AS (
    SELECT
        Treasure_ID,
        Treasure_Name,
        Treasure_Type,
        Estimated_Value,
        Discovery_Date,
        Discovery_Island
    FROM Treasures_Collected
  );

-- ステータス確認（ACTIVE になってから②③を実行）
SHOW CORTEX SEARCH SERVICES;

-- ② 動作確認 — "jewelry" タイプで検索
WITH raw AS (
    SELECT PARSE_JSON(
        SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
            '***."frostfriday-week107".treasure_search_service',
            '{
                "multi_index_query": {                                                                                      
                    "Treasure_Type": [{"text": "sparkling transparent precious gemstone"}]                                                                  
                }, 
                "columns": ["Treasure_Name", "Treasure_Type", "Estimated_Value", "Discovery_Date", "Discovery_Island"],
                "limit": 10
            }'
        )
    )['results'] AS results
)
SELECT
    f.value['Treasure_Name']::VARCHAR                  AS Treasure_Name,
    f.value['Treasure_Type']::VARCHAR                  AS Treasure_Type,
    f.value['Estimated_Value']::FLOAT                  AS Estimated_Value,
    f.value['Discovery_Date']::DATE                    AS Discovery_Date,
    f.value['Discovery_Island']::VARCHAR               AS Discovery_Island,
    f.value['@scores']['text_match']::FLOAT            AS text_match,
    f.value['@scores']['cosine_similarity']::FLOAT     AS cosine_sim,
    f.value['@scores']['reranker_score']::FLOAT        AS reranker_score
FROM raw, LATERAL FLATTEN(input => results) f;

-- ③ 絞り込み検索 — Nassau島のJewels
WITH raw AS (
    SELECT PARSE_JSON(
        SNOWFLAKE.CORTEX.SEARCH_PREVIEW(
            '***."frostfriday-week107".treasure_search_service',
            '{
                "multi_index_query": {                                                                                      
                    "Treasure_Name": [{"text": "sparkling transparent precious gemstone"}]                                                                  
                }, 
                "columns": ["Treasure_Name", "Treasure_Type", "Estimated_Value", "Discovery_Date", "Discovery_Island"],
                "filter": {"@eq": {"Discovery_Island": "Nassau"}},
                "limit": 10
            }'
        )
    )['results'] AS results
)
SELECT
    f.value['Treasure_Name']::VARCHAR                  AS Treasure_Name,
    f.value['Treasure_Type']::VARCHAR                  AS Treasure_Type,
    f.value['Estimated_Value']::FLOAT                  AS Estimated_Value,
    f.value['Discovery_Date']::DATE                    AS Discovery_Date,
    f.value['Discovery_Island']::VARCHAR               AS Discovery_Island,
    f.value['@scores']['text_match']::FLOAT            AS text_match,
    f.value['@scores']['cosine_similarity']::FLOAT     AS cosine_sim,
    f.value['@scores']['reranker_score']::FLOAT        AS reranker_score
FROM raw, LATERAL FLATTEN(input => results) f;

