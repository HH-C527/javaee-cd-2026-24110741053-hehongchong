-- =====================================================================
-- 自然音乐歌单推荐与收藏系统 —— 数据库建库脚本（DDL，唯一来源）
-- 数据库：H2 文件库（MySQL 兼容模式），兼容 MySQL 5.7 语法
-- 说明：表结构与索引以本脚本为唯一来源；应用启动时由 SchemaInit 从
--       classpath 读取并执行本脚本，Java 代码内不再内联重复建表语句。
--       本脚本亦可用于独立建库、环境复现与评审核查。
-- =====================================================================

-- 用户表（演示用户，收藏功能基于当前会话用户）
CREATE TABLE IF NOT EXISTS user (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    username   VARCHAR(50)  NOT NULL UNIQUE,
    nickname   VARCHAR(100),
    avatar     VARCHAR(50)
);

-- 歌曲表（自然音乐 / 白噪音）
CREATE TABLE IF NOT EXISTS song (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    title         VARCHAR(200) NOT NULL,
    artist        VARCHAR(100),
    category      VARCHAR(50),          -- 自然声类型：雨声/森林/海浪/鸟鸣/溪流/风声/篝火/虫鸣
    mood          VARCHAR(50),         -- 情绪：放松/专注/助眠/冥想
    duration_sec  INT DEFAULT 0,
    play_count    INT DEFAULT 0,
    cover         VARCHAR(100)
);

-- 歌单表
CREATE TABLE IF NOT EXISTS playlist (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(200) NOT NULL,
    description VARCHAR(500),
    category    VARCHAR(50),             -- 分类：助眠/专注/放松/冥想
    cover       VARCHAR(100),
    play_count  INT DEFAULT 0,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 标签表（歌单标签，用于分类与推荐）
CREATE TABLE IF NOT EXISTS tag (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL UNIQUE,
    category   VARCHAR(50)              -- 标签类别：自然声/场景/情绪
);

-- 歌单-歌曲关联表（多对多，sort_order 控制歌单内歌曲顺序）
CREATE TABLE IF NOT EXISTS playlist_song (
    playlist_id BIGINT NOT NULL,
    song_id     BIGINT NOT NULL,
    sort_order  INT DEFAULT 0,
    PRIMARY KEY (playlist_id, song_id)
);

-- 歌单-标签关联表（多对多）
CREATE TABLE IF NOT EXISTS playlist_tag (
    playlist_id BIGINT NOT NULL,
    tag_id      BIGINT NOT NULL,
    PRIMARY KEY (playlist_id, tag_id)
);

-- 收藏表（同一用户对同一歌单仅可收藏一次）
CREATE TABLE IF NOT EXISTS favorite (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id     BIGINT NOT NULL,
    playlist_id BIGINT NOT NULL,
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user_id, playlist_id)
);

-- 常用查询索引（与 DAO 查询条件对应）
CREATE INDEX IF NOT EXISTS idx_playlist_song_playlist ON playlist_song (playlist_id);
CREATE INDEX IF NOT EXISTS idx_playlist_tag_tag         ON playlist_tag (tag_id);
CREATE INDEX IF NOT EXISTS idx_favorite_user            ON favorite (user_id);
CREATE INDEX IF NOT EXISTS idx_favorite_playlist       ON favorite (playlist_id);
