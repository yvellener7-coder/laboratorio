-- =====================================================
-- SCHEMA SQL - Agregador de Notícias com Personalização
-- Instituto Politécnico Industrial de Luanda (IPIL)
-- Laboratório #02 - Terceiro Trimestre 2025/2026
-- =====================================================

PRAGMA foreign_keys = ON;

-- =====================================================
-- 1. TABELA DE UTILIZADORES
-- =====================================================
CREATE TABLE IF NOT EXISTS users (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    full_name       TEXT NOT NULL,
    email           TEXT UNIQUE NOT NULL,
    password_hash   TEXT NOT NULL,
    
    -- Campos adicionais úteis
    is_active       BOOLEAN DEFAULT 1,
    last_login      DATETIME,
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME DEFAULT CURRENT_TIMESTAMP,

    CHECK (length(full_name) >= 3),
    CHECK (email LIKE '%@%.%')
);

-- =====================================================
-- 2. TABELA DE PREFERÊNCIAS (Categorias favoritas)
-- =====================================================
CREATE TABLE IF NOT EXISTS preferences (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER NOT NULL,
    category        TEXT NOT NULL,           -- ex: 'technology', 'sports', 'health'
    
    created_at      DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE(user_id, category)                 -- Um usuário não pode ter a mesma categoria duplicada
);

-- =====================================================
-- 3. TABELA DE FAVORITOS (Artigos guardados)
-- =====================================================
CREATE TABLE IF NOT EXISTS favorites (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id         INTEGER NOT NULL,
    
    -- Dados da notícia vindos da API
    article_id      TEXT NOT NULL,           -- ID externo da API (ex: NewsAPI)
    title           TEXT NOT NULL,
    description     TEXT,
    url             TEXT NOT NULL,
    image_url       TEXT,
    source_name     TEXT,
    published_at    DATETIME,
    category        TEXT,                     -- Categoria no momento em que foi salvo
    
    -- Metadados do favorito
    saved_at        DATETIME DEFAULT CURRENT_TIMESTAMP,
    notes           TEXT,                     -- Campo inovador: permite ao usuário adicionar notas pessoais
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE(user_id, article_id)               -- Impede duplicar o mesmo artigo
);

-- =====================================================
-- ÍNDICES PARA MELHOR PERFORMANCE
-- =====================================================
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_active ON users(is_active);

CREATE INDEX IF NOT EXISTS idx_preferences_user ON preferences(user_id);
CREATE INDEX IF NOT EXISTS idx_preferences_category ON preferences(category);

CREATE INDEX IF NOT EXISTS idx_favorites_user ON favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_favorites_article ON favorites(article_id);
CREATE INDEX IF NOT EXISTS idx_favorites_saved ON favorites(saved_at DESC);
CREATE INDEX IF NOT EXISTS idx_favorites_category ON favorites(category);

-- =====================================================
-- TRIGGERS
-- =====================================================

-- Atualiza automaticamente o campo updated_at na tabela users
CREATE TRIGGER IF NOT EXISTS trg_users_updated_at 
AFTER UPDATE ON users
BEGIN
    UPDATE users 
    SET updated_at = CURRENT_TIMESTAMP 
    WHERE id = NEW.id;
END;

-- =====================================================
-- VIEWS (Inovação útil para o projeto)
-- =====================================================

-- View que mostra os favoritos com informação completa do usuário
CREATE VIEW IF NOT EXISTS vw_user_favorites AS
SELECT 
    f.id,
    f.user_id,
    u.full_name,
    u.email,
    f.article_id,
    f.title,
    f.description,
    f.url,
    f.image_url,
    f.source_name,
    f.published_at,
    f.category,
    f.saved_at,
    f.notes
FROM favorites f
JOIN users u ON f.user_id = u.id
WHERE u.is_active = 1;

-- =====================================================
-- DADOS INICIAIS (Seed) - Usuário Admin e Categorias Recomendadas
-- =====================================================
INSERT OR IGNORE INTO users (id, full_name, email, password_hash, is_active) 
VALUES (1, 'Administrador', 'admin@exemplo.com', '8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918', 1);

INSERT OR IGNORE INTO preferences (user_id, category) 
SELECT 1, category FROM (
    VALUES 
        ('technology'), ('business'), ('health'), 
        ('science'), ('sports'), ('entertainment'),
        ('politics'), ('world'), ('general')
) AS categories(category)
WHERE NOT EXISTS (
    SELECT 1 FROM preferences 
    WHERE user_id = 1 AND category = categories.category
);

-- =====================================================
-- COMENTÁRIOS FINAIS
-- =====================================================
/*
Recomendações de uso:

1. Use esta schema com SQLite (recomendado para o projeto)
2. As tabelas estão otimizadas com índices importantes
3. Adicionei campos úteis: is_active, last_login, notes
4. Criei uma VIEW para facilitar consultas de favoritos
5. Incluí validações básicas com CHECK
6. Foreign Keys com ON DELETE CASCADE para limpeza automática
7. Os dados iniciais (seeds) devem ser inseridos pela aplicação Python para evitar erros de foreign key
*/
