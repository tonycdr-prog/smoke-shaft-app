-- Row Level Security Policies for Multi-Tenancy
-- All data is isolated by company_id

-- Enable RLS on all tables
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE sites ENABLE ROW LEVEL SECURITY;
ALTER TABLE buildings ENABLE ROW LEVEL SECURITY;
ALTER TABLE smoke_shafts ENABLE ROW LEVEL SECURITY;
ALTER TABLE components ENABLE ROW LEVEL SECURITY;
ALTER TABLE checklist_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE checklist_template_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE defect_severity_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE visits ENABLE ROW LEVEL SECURITY;
ALTER TABLE checklist_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE defects ENABLE ROW LEVEL SECURITY;
ALTER TABLE signatures ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- Get user's company_id from their auth.uid()
CREATE OR REPLACE FUNCTION get_user_company_id()
RETURNS UUID AS $$
BEGIN
    RETURN (
        SELECT company_id
        FROM users
        WHERE id = auth.uid()
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Check if user belongs to company
CREATE OR REPLACE FUNCTION user_belongs_to_company(target_company_id UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM users
        WHERE id = auth.uid()
        AND company_id = target_company_id
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- COMPANIES POLICIES
-- ============================================================================

-- Users can only see their own company
CREATE POLICY "Users can view own company"
    ON companies FOR SELECT
    USING (user_belongs_to_company(id));

-- Only admin can update company (future: add admin role check)
CREATE POLICY "Users can update own company"
    ON companies FOR UPDATE
    USING (user_belongs_to_company(id));

-- ============================================================================
-- USERS POLICIES
-- ============================================================================

-- Users can see other users in their company
CREATE POLICY "Users can view company members"
    ON users FOR SELECT
    USING (company_id = get_user_company_id());

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
    ON users FOR UPDATE
    USING (id = auth.uid());

-- ============================================================================
-- SITES POLICIES
-- ============================================================================

CREATE POLICY "Users can view company sites"
    ON sites FOR SELECT
    USING (company_id = get_user_company_id());

CREATE POLICY "Users can insert company sites"
    ON sites FOR INSERT
    WITH CHECK (company_id = get_user_company_id());

CREATE POLICY "Users can update company sites"
    ON sites FOR UPDATE
    USING (company_id = get_user_company_id());

CREATE POLICY "Users can delete company sites"
    ON sites FOR DELETE
    USING (company_id = get_user_company_id());

-- ============================================================================
-- BUILDINGS POLICIES (via site's company)
-- ============================================================================

CREATE POLICY "Users can view company buildings"
    ON buildings FOR SELECT
    USING (
        site_id IN (
            SELECT id FROM sites WHERE company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can insert company buildings"
    ON buildings FOR INSERT
    WITH CHECK (
        site_id IN (
            SELECT id FROM sites WHERE company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can update company buildings"
    ON buildings FOR UPDATE
    USING (
        site_id IN (
            SELECT id FROM sites WHERE company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can delete company buildings"
    ON buildings FOR DELETE
    USING (
        site_id IN (
            SELECT id FROM sites WHERE company_id = get_user_company_id()
        )
    );

-- ============================================================================
-- SMOKE_SHAFTS POLICIES (via building → site → company)
-- ============================================================================

CREATE POLICY "Users can view company smoke shafts"
    ON smoke_shafts FOR SELECT
    USING (
        building_id IN (
            SELECT b.id FROM buildings b
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can insert company smoke shafts"
    ON smoke_shafts FOR INSERT
    WITH CHECK (
        building_id IN (
            SELECT b.id FROM buildings b
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can update company smoke shafts"
    ON smoke_shafts FOR UPDATE
    USING (
        building_id IN (
            SELECT b.id FROM buildings b
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can delete company smoke shafts"
    ON smoke_shafts FOR DELETE
    USING (
        building_id IN (
            SELECT b.id FROM buildings b
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

-- ============================================================================
-- COMPONENTS POLICIES (via shaft → building → site → company)
-- ============================================================================

CREATE POLICY "Users can view company components"
    ON components FOR SELECT
    USING (
        shaft_id IN (
            SELECT ss.id FROM smoke_shafts ss
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can manage company components"
    ON components FOR ALL
    USING (
        shaft_id IN (
            SELECT ss.id FROM smoke_shafts ss
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

-- ============================================================================
-- CHECKLIST TEMPLATES POLICIES
-- ============================================================================

-- Users can see default templates (company_id IS NULL) AND their company's templates
CREATE POLICY "Users can view templates"
    ON checklist_templates FOR SELECT
    USING (
        company_id IS NULL
        OR company_id = get_user_company_id()
    );

CREATE POLICY "Users can manage company templates"
    ON checklist_templates FOR ALL
    USING (company_id = get_user_company_id());

-- ============================================================================
-- CHECKLIST TEMPLATE ITEMS POLICIES
-- ============================================================================

CREATE POLICY "Users can view template items"
    ON checklist_template_items FOR SELECT
    USING (
        template_id IN (
            SELECT id FROM checklist_templates
            WHERE company_id IS NULL OR company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can manage company template items"
    ON checklist_template_items FOR ALL
    USING (
        template_id IN (
            SELECT id FROM checklist_templates
            WHERE company_id = get_user_company_id()
        )
    );

-- ============================================================================
-- DEFECT SEVERITY LEVELS POLICIES
-- ============================================================================

CREATE POLICY "Users can view severity levels"
    ON defect_severity_levels FOR SELECT
    USING (
        company_id IS NULL
        OR company_id = get_user_company_id()
    );

CREATE POLICY "Users can manage company severity levels"
    ON defect_severity_levels FOR ALL
    USING (company_id = get_user_company_id());

-- ============================================================================
-- VISITS POLICIES (via shaft → building → site → company)
-- ============================================================================

CREATE POLICY "Users can view company visits"
    ON visits FOR SELECT
    USING (
        shaft_id IN (
            SELECT ss.id FROM smoke_shafts ss
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can manage company visits"
    ON visits FOR ALL
    USING (
        shaft_id IN (
            SELECT ss.id FROM smoke_shafts ss
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

-- ============================================================================
-- CHECKLIST RESPONSES POLICIES (via visit)
-- ============================================================================

CREATE POLICY "Users can view company responses"
    ON checklist_responses FOR SELECT
    USING (
        visit_id IN (
            SELECT v.id FROM visits v
            JOIN smoke_shafts ss ON v.shaft_id = ss.id
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can manage company responses"
    ON checklist_responses FOR ALL
    USING (
        visit_id IN (
            SELECT v.id FROM visits v
            JOIN smoke_shafts ss ON v.shaft_id = ss.id
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

-- ============================================================================
-- PHOTOS POLICIES (via visit)
-- ============================================================================

CREATE POLICY "Users can view company photos"
    ON photos FOR SELECT
    USING (
        visit_id IN (
            SELECT v.id FROM visits v
            JOIN smoke_shafts ss ON v.shaft_id = ss.id
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can manage company photos"
    ON photos FOR ALL
    USING (
        visit_id IN (
            SELECT v.id FROM visits v
            JOIN smoke_shafts ss ON v.shaft_id = ss.id
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

-- ============================================================================
-- DEFECTS POLICIES (via visit)
-- ============================================================================

CREATE POLICY "Users can view company defects"
    ON defects FOR SELECT
    USING (
        visit_id IN (
            SELECT v.id FROM visits v
            JOIN smoke_shafts ss ON v.shaft_id = ss.id
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can manage company defects"
    ON defects FOR ALL
    USING (
        visit_id IN (
            SELECT v.id FROM visits v
            JOIN smoke_shafts ss ON v.shaft_id = ss.id
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

-- ============================================================================
-- SIGNATURES POLICIES (via visit)
-- ============================================================================

CREATE POLICY "Users can view company signatures"
    ON signatures FOR SELECT
    USING (
        visit_id IN (
            SELECT v.id FROM visits v
            JOIN smoke_shafts ss ON v.shaft_id = ss.id
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );

CREATE POLICY "Users can manage company signatures"
    ON signatures FOR ALL
    USING (
        visit_id IN (
            SELECT v.id FROM visits v
            JOIN smoke_shafts ss ON v.shaft_id = ss.id
            JOIN buildings b ON ss.building_id = b.id
            JOIN sites s ON b.site_id = s.id
            WHERE s.company_id = get_user_company_id()
        )
    );
