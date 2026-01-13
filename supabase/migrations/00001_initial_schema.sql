-- Smoke Shaft PPM App - Initial Schema
-- This schema mirrors the local Drift database for sync

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- COMPANIES & USERS
-- ============================================================================

CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    address TEXT,
    phone VARCHAR(50),
    email VARCHAR(255),
    logo_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    email VARCHAR(255) NOT NULL UNIQUE,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    role VARCHAR(50) DEFAULT 'engineer',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_users_company ON users(company_id);
CREATE INDEX idx_users_email ON users(email);

-- ============================================================================
-- ASSET HIERARCHY: Sites → Buildings → SmokeShafts → Components
-- ============================================================================

CREATE TABLE sites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    address TEXT NOT NULL,
    postcode VARCHAR(20),
    contact_name VARCHAR(255),
    contact_phone VARCHAR(50),
    contact_email VARCHAR(255),
    notes TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_sites_company ON sites(company_id);

CREATE TABLE buildings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    site_id UUID NOT NULL REFERENCES sites(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    address TEXT,
    floors INTEGER,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_buildings_site ON buildings(site_id);

-- Shaft types enum
CREATE TYPE shaft_type AS ENUM ('natural', 'mechanical');

CREATE TABLE smoke_shafts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    building_id UUID NOT NULL REFERENCES buildings(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    type shaft_type DEFAULT 'natural',
    location TEXT,
    qr_code VARCHAR(255),
    nfc_tag_id VARCHAR(255),
    manufacturer VARCHAR(255),
    model VARCHAR(255),
    serial_number VARCHAR(255),
    install_date DATE,
    warranty_expiry DATE,
    next_service_due DATE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_smoke_shafts_building ON smoke_shafts(building_id);
CREATE INDEX idx_smoke_shafts_qr ON smoke_shafts(qr_code);
CREATE INDEX idx_smoke_shafts_nfc ON smoke_shafts(nfc_tag_id);

-- Component types enum
CREATE TYPE component_type AS ENUM (
    'aov', 'smoke_damper', 'control_panel', 'fire_alarm_interface',
    'extract_fan', 'inlet_damper', 'inverter_vfd', 'pressure_sensor',
    'smoke_detector', 'other'
);

CREATE TABLE components (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    shaft_id UUID NOT NULL REFERENCES smoke_shafts(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    type component_type DEFAULT 'other',
    manufacturer VARCHAR(255),
    model VARCHAR(255),
    serial_number VARCHAR(255),
    location TEXT,
    qr_code VARCHAR(255),
    nfc_tag_id VARCHAR(255),
    install_date DATE,
    warranty_expiry DATE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_components_shaft ON components(shaft_id);

-- ============================================================================
-- CHECKLISTS
-- ============================================================================

-- Response types enum
CREATE TYPE response_type AS ENUM (
    'pass_fail_na', 'numeric', 'text', 'photo', 'multi_select', 'yes_no'
);

CREATE TABLE checklist_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    shaft_type VARCHAR(20), -- natural, mechanical, or null for both
    service_type VARCHAR(50), -- ppm, commissioning, reactive, annual
    is_default BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_checklist_templates_company ON checklist_templates(company_id);

CREATE TABLE checklist_template_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    template_id UUID NOT NULL REFERENCES checklist_templates(id) ON DELETE CASCADE,
    section VARCHAR(255),
    question TEXT NOT NULL,
    response_type response_type DEFAULT 'pass_fail_na',
    unit VARCHAR(50),
    min_value DOUBLE PRECISION,
    max_value DOUBLE PRECISION,
    options JSONB, -- For multi_select
    is_required BOOLEAN DEFAULT TRUE,
    photo_required BOOLEAN DEFAULT FALSE,
    help_text TEXT,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_checklist_template_items_template ON checklist_template_items(template_id);

-- ============================================================================
-- DEFECT SEVERITY LEVELS
-- ============================================================================

CREATE TABLE defect_severity_levels (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,
    description TEXT,
    color VARCHAR(20),
    sort_order INTEGER DEFAULT 0,
    is_default BOOLEAN DEFAULT FALSE,
    requires_immediate_action BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_defect_severity_company ON defect_severity_levels(company_id);

-- ============================================================================
-- VISITS
-- ============================================================================

-- Visit types and status enums
CREATE TYPE visit_type AS ENUM ('ppm', 'commissioning', 'reactive', 'annual');
CREATE TYPE visit_status AS ENUM ('scheduled', 'in_progress', 'completed', 'cancelled');

CREATE TABLE visits (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    shaft_id UUID NOT NULL REFERENCES smoke_shafts(id) ON DELETE CASCADE,
    engineer_id UUID REFERENCES users(id),
    template_id UUID REFERENCES checklist_templates(id),
    type visit_type DEFAULT 'ppm',
    status visit_status DEFAULT 'scheduled',
    scheduled_date TIMESTAMPTZ NOT NULL,
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    notes TEXT,
    engineer_signature_id UUID,
    client_signature_id UUID,
    client_name VARCHAR(255),
    pdf_url TEXT,
    local_pdf_path TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_visits_shaft ON visits(shaft_id);
CREATE INDEX idx_visits_engineer ON visits(engineer_id);
CREATE INDEX idx_visits_scheduled ON visits(scheduled_date);
CREATE INDEX idx_visits_status ON visits(status);

-- ============================================================================
-- CHECKLIST RESPONSES
-- ============================================================================

CREATE TABLE checklist_responses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    visit_id UUID NOT NULL REFERENCES visits(id) ON DELETE CASCADE,
    template_item_id UUID NOT NULL REFERENCES checklist_template_items(id),
    component_id UUID REFERENCES components(id),
    pass_fail_value VARCHAR(10), -- pass, fail, na
    numeric_value DOUBLE PRECISION,
    text_value TEXT,
    selected_options JSONB,
    bool_value BOOLEAN,
    notes TEXT,
    has_defect BOOLEAN DEFAULT FALSE,
    responded_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_checklist_responses_visit ON checklist_responses(visit_id);

-- ============================================================================
-- PHOTOS
-- ============================================================================

CREATE TYPE photo_type AS ENUM ('checklist', 'defect', 'defect_closure', 'general');
CREATE TYPE sync_status AS ENUM ('pending', 'uploading', 'synced', 'failed');

CREATE TABLE photos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    visit_id UUID REFERENCES visits(id) ON DELETE CASCADE,
    response_id UUID REFERENCES checklist_responses(id) ON DELETE CASCADE,
    defect_id UUID, -- FK added after defects table
    type photo_type DEFAULT 'general',
    local_path TEXT NOT NULL,
    thumbnail_path TEXT,
    file_size INTEGER,
    width INTEGER,
    height INTEGER,
    remote_url TEXT,
    thumbnail_url TEXT,
    sync_status sync_status DEFAULT 'pending',
    upload_attempts INTEGER DEFAULT 0,
    last_error TEXT,
    caption TEXT,
    captured_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_photos_visit ON photos(visit_id);
CREATE INDEX idx_photos_sync ON photos(sync_status);

-- ============================================================================
-- DEFECTS
-- ============================================================================

CREATE TYPE defect_status AS ENUM ('open', 'in_progress', 'closed', 'deferred');

CREATE TABLE defects (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    visit_id UUID NOT NULL REFERENCES visits(id) ON DELETE CASCADE,
    component_id UUID REFERENCES components(id),
    response_id UUID REFERENCES checklist_responses(id),
    severity_id UUID REFERENCES defect_severity_levels(id),
    reported_by_id UUID REFERENCES users(id),
    closed_by_id UUID REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    status defect_status DEFAULT 'open',
    location TEXT,
    recommended_action TEXT,
    closed_at TIMESTAMPTZ,
    closure_notes TEXT,
    closure_photo_id UUID,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_defects_visit ON defects(visit_id);
CREATE INDEX idx_defects_status ON defects(status);

-- Add FK from photos to defects
ALTER TABLE photos ADD CONSTRAINT fk_photos_defect
    FOREIGN KEY (defect_id) REFERENCES defects(id) ON DELETE CASCADE;

-- ============================================================================
-- SIGNATURES
-- ============================================================================

CREATE TYPE signature_type AS ENUM ('engineer', 'client');

CREATE TABLE signatures (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    visit_id UUID NOT NULL REFERENCES visits(id) ON DELETE CASCADE,
    type signature_type DEFAULT 'engineer',
    signer_name VARCHAR(255) NOT NULL,
    signer_title VARCHAR(255),
    signer_email VARCHAR(255),
    local_path TEXT NOT NULL,
    svg_data TEXT,
    remote_url TEXT,
    sync_status VARCHAR(20) DEFAULT 'pending',
    signed_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_signatures_visit ON signatures(visit_id);

-- Update visit signature FKs
ALTER TABLE visits ADD CONSTRAINT fk_visits_engineer_sig
    FOREIGN KEY (engineer_signature_id) REFERENCES signatures(id);
ALTER TABLE visits ADD CONSTRAINT fk_visits_client_sig
    FOREIGN KEY (client_signature_id) REFERENCES signatures(id);

-- ============================================================================
-- UPDATED_AT TRIGGERS
-- ============================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to all tables
CREATE TRIGGER update_companies_updated_at BEFORE UPDATE ON companies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_sites_updated_at BEFORE UPDATE ON sites
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_buildings_updated_at BEFORE UPDATE ON buildings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_smoke_shafts_updated_at BEFORE UPDATE ON smoke_shafts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_components_updated_at BEFORE UPDATE ON components
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_checklist_templates_updated_at BEFORE UPDATE ON checklist_templates
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_checklist_template_items_updated_at BEFORE UPDATE ON checklist_template_items
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_defect_severity_levels_updated_at BEFORE UPDATE ON defect_severity_levels
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_visits_updated_at BEFORE UPDATE ON visits
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_checklist_responses_updated_at BEFORE UPDATE ON checklist_responses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_photos_updated_at BEFORE UPDATE ON photos
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_defects_updated_at BEFORE UPDATE ON defects
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_signatures_updated_at BEFORE UPDATE ON signatures
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
