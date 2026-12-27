-- AlphaPost Database Schema (Supabase / PostgreSQL)
-- Niche: Technology (AI tools, SaaS, Android/iOS, Cybersecurity, Software updates, Cloud)
-- Target Audience: Tier-1 (USA, UK, CA, AU) High CPM/CPC

-- 1. App Settings Table (API keys, SEO provider, Adsterra config, Blogger & GSC settings)
CREATE TABLE IF NOT EXISTS app_settings (
    id SERIAL PRIMARY KEY,
    key_name VARCHAR(100) UNIQUE NOT NULL,
    key_value TEXT,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Default settings seed
INSERT INTO app_settings (key_name, key_value) VALUES
('supabase_url', ''),
('supabase_anon_key', ''),
('gemini_api_key', ''),
('seo_provider', 'serper'), -- 'serper' or 'tavily'
('seo_api_key', ''),
('blogger_blog_id', ''),
('gsc_site_url', ''),
('adsterra_ad_code', '<script type="text/javascript">...</script>'),
('adsterra_insert_h2_index', '2'),
('auto_post_active', 'true'),
('posts_per_day', '1'),
('posting_time_ist', '09:00')
ON CONFLICT (key_name) DO NOTHING;

-- 2. Posts Table (Tracks all generated, published, and republished tech blog posts)
CREATE TABLE IF NOT EXISTS posts (
    id SERIAL PRIMARY KEY,
    blogger_post_id VARCHAR(100) UNIQUE,
    slug VARCHAR(255) UNIQUE NOT NULL,
    seo_title VARCHAR(255) NOT NULL,
    meta_description TEXT,
    labels TEXT[], -- e.g. ['AI Tools', 'SaaS', 'Android']
    html_content TEXT NOT NULL,
    image_search_query VARCHAR(255),
    target_keyword VARCHAR(255) NOT NULL,
    search_intent VARCHAR(100),
    status VARCHAR(50) DEFAULT 'published', -- 'queued', 'published', 'republished', 'failed'
    index_status VARCHAR(50) DEFAULT 'Pending Index', -- 'Pending Index', 'Indexed'
    ad_injected BOOLEAN DEFAULT TRUE,
    -- GSC Metrics
    clicks INTEGER DEFAULT 0,
    impressions INTEGER DEFAULT 0,
    ctr NUMERIC(5,2) DEFAULT 0.00,
    avg_position NUMERIC(5,2) DEFAULT 99.00,
    -- Timestamps
    published_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_republished_at TIMESTAMP WITH TIME ZONE,
    gsc_synced_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Index for quick lookups by slug and target keyword
CREATE INDEX IF NOT EXISTS idx_posts_slug ON posts(slug);
CREATE INDEX IF NOT EXISTS idx_posts_keyword ON posts(target_keyword);
CREATE INDEX IF NOT EXISTS idx_posts_status ON posts(status);

-- 3. Automation Logs Table (Tracks daily posts, GSC syncs, republish runs, and errors)
CREATE TABLE IF NOT EXISTS automation_logs (
    id SERIAL PRIMARY KEY,
    event_type VARCHAR(50) NOT NULL, -- 'daily_post', 'gsc_sync', 'republish', 'error'
    status VARCHAR(20) NOT NULL, -- 'success', 'failed', 'info'
    message TEXT NOT NULL,
    details JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_logs_event_type ON automation_logs(event_type);
CREATE INDEX IF NOT EXISTS idx_logs_created_at ON automation_logs(created_at DESC);
