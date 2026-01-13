-- Seed Data: Default severity levels and BS 7346-8 checklist templates
-- These are system defaults (company_id IS NULL) visible to all companies

-- ============================================================================
-- DEFAULT DEFECT SEVERITY LEVELS
-- ============================================================================

INSERT INTO defect_severity_levels (id, company_id, name, description, color, sort_order, is_default, requires_immediate_action) VALUES
    ('00000000-0000-0000-0000-000000000001', NULL, 'Critical', 'Requires immediate action - safety risk', '#D32F2F', 1, TRUE, TRUE),
    ('00000000-0000-0000-0000-000000000002', NULL, 'High', 'Requires urgent attention within 24 hours', '#F44336', 2, TRUE, FALSE),
    ('00000000-0000-0000-0000-000000000003', NULL, 'Medium', 'Should be addressed within 7 days', '#FFA726', 3, TRUE, FALSE),
    ('00000000-0000-0000-0000-000000000004', NULL, 'Low', 'Can be addressed at next scheduled visit', '#4CAF50', 4, TRUE, FALSE);

-- ============================================================================
-- BS 7346-8 CHECKLIST TEMPLATE - NATURAL SMOKE SHAFT PPM
-- ============================================================================

INSERT INTO checklist_templates (id, company_id, name, description, shaft_type, service_type, is_default, is_active, sort_order) VALUES
    ('00000000-0000-0000-1000-000000000001', NULL, 'Natural Smoke Shaft PPM', 'BS 7346-8 compliant checklist for natural smoke ventilation shaft PPM', 'natural', 'ppm', TRUE, TRUE, 1);

-- Natural Shaft Checklist Items
INSERT INTO checklist_template_items (id, template_id, section, question, response_type, unit, is_required, photo_required, help_text, sort_order) VALUES
    -- General Inspection
    ('00000000-0000-1000-0001-000000000001', '00000000-0000-0000-1000-000000000001', 'General Inspection', 'Visual inspection of shaft structure', 'pass_fail_na', NULL, TRUE, FALSE, 'Check for structural damage, corrosion, or obstructions', 1),
    ('00000000-0000-1000-0001-000000000002', '00000000-0000-0000-1000-000000000001', 'General Inspection', 'Access to all components clear', 'pass_fail_na', NULL, TRUE, FALSE, 'Ensure maintenance access is unobstructed', 2),
    ('00000000-0000-1000-0001-000000000003', '00000000-0000-0000-1000-000000000001', 'General Inspection', 'Shaft identification labels present', 'pass_fail_na', NULL, TRUE, FALSE, 'Check asset labels are legible', 3),

    -- AOV Testing
    ('00000000-0000-1000-0001-000000000010', '00000000-0000-0000-1000-000000000001', 'AOV Testing', 'AOV opens fully on fire signal', 'pass_fail_na', NULL, TRUE, TRUE, 'Test fire alarm trigger - photo required', 10),
    ('00000000-0000-1000-0001-000000000011', '00000000-0000-0000-1000-000000000001', 'AOV Testing', 'AOV opening time', 'numeric', 'seconds', TRUE, FALSE, 'Time from signal to fully open (max 60s per BS 7346-8)', 11),
    ('00000000-0000-1000-0001-000000000012', '00000000-0000-0000-1000-000000000001', 'AOV Testing', 'AOV closes fully on reset', 'pass_fail_na', NULL, TRUE, FALSE, 'Verify complete closure', 12),
    ('00000000-0000-1000-0001-000000000013', '00000000-0000-0000-1000-000000000001', 'AOV Testing', 'Manual override functional', 'pass_fail_na', NULL, TRUE, FALSE, 'Test manual override mechanism', 13),
    ('00000000-0000-1000-0001-000000000014', '00000000-0000-0000-1000-000000000001', 'AOV Testing', 'Weather seals condition', 'pass_fail_na', NULL, TRUE, FALSE, 'Check for deterioration or damage', 14),

    -- Control Panel
    ('00000000-0000-1000-0001-000000000020', '00000000-0000-0000-1000-000000000001', 'Control Panel', 'Panel power indicator lit', 'pass_fail_na', NULL, TRUE, FALSE, 'Mains power LED', 20),
    ('00000000-0000-1000-0001-000000000021', '00000000-0000-0000-1000-000000000001', 'Control Panel', 'Battery backup voltage', 'numeric', 'V', TRUE, FALSE, 'Measure backup battery voltage', 21),
    ('00000000-0000-1000-0001-000000000022', '00000000-0000-0000-1000-000000000001', 'Control Panel', 'No fault indicators showing', 'pass_fail_na', NULL, TRUE, FALSE, 'Check for fault LEDs', 22),
    ('00000000-0000-1000-0001-000000000023', '00000000-0000-0000-1000-000000000001', 'Control Panel', 'Fire alarm interface functional', 'pass_fail_na', NULL, TRUE, FALSE, 'Test FA panel communication', 23),

    -- Smoke Dampers
    ('00000000-0000-1000-0001-000000000030', '00000000-0000-0000-1000-000000000001', 'Smoke Dampers', 'All dampers open on fire signal', 'pass_fail_na', NULL, TRUE, FALSE, 'Test each damper operation', 30),
    ('00000000-0000-1000-0001-000000000031', '00000000-0000-0000-1000-000000000001', 'Smoke Dampers', 'Damper blade condition', 'pass_fail_na', NULL, TRUE, FALSE, 'Check for damage or corrosion', 31),
    ('00000000-0000-1000-0001-000000000032', '00000000-0000-0000-1000-000000000001', 'Smoke Dampers', 'Actuator operation smooth', 'pass_fail_na', NULL, TRUE, FALSE, 'Listen for unusual noises', 32),

    -- Documentation
    ('00000000-0000-1000-0001-000000000040', '00000000-0000-0000-1000-000000000001', 'Documentation', 'O&M manual on site', 'pass_fail_na', NULL, FALSE, FALSE, 'Check availability of documentation', 40),
    ('00000000-0000-1000-0001-000000000041', '00000000-0000-0000-1000-000000000001', 'Documentation', 'Previous service records reviewed', 'pass_fail_na', NULL, FALSE, FALSE, 'Review maintenance history', 41),
    ('00000000-0000-1000-0001-000000000042', '00000000-0000-0000-1000-000000000001', 'Documentation', 'Additional notes', 'text', NULL, FALSE, FALSE, 'Any other observations', 42);

-- ============================================================================
-- BS 7346-8 CHECKLIST TEMPLATE - MECHANICAL SMOKE SHAFT PPM
-- ============================================================================

INSERT INTO checklist_templates (id, company_id, name, description, shaft_type, service_type, is_default, is_active, sort_order) VALUES
    ('00000000-0000-0000-1000-000000000002', NULL, 'Mechanical Smoke Shaft PPM', 'BS 7346-8 compliant checklist for mechanical smoke ventilation shaft PPM', 'mechanical', 'ppm', TRUE, TRUE, 2);

-- Mechanical Shaft Checklist Items
INSERT INTO checklist_template_items (id, template_id, section, question, response_type, unit, min_value, max_value, is_required, photo_required, help_text, sort_order) VALUES
    -- General Inspection
    ('00000000-0000-1000-0002-000000000001', '00000000-0000-0000-1000-000000000002', 'General Inspection', 'Visual inspection of shaft structure', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Check for structural damage, corrosion, or obstructions', 1),
    ('00000000-0000-1000-0002-000000000002', '00000000-0000-0000-1000-000000000002', 'General Inspection', 'Access to all components clear', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Ensure maintenance access is unobstructed', 2),
    ('00000000-0000-1000-0002-000000000003', '00000000-0000-0000-1000-000000000002', 'General Inspection', 'Shaft identification labels present', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Check asset labels are legible', 3),

    -- Extract Fan
    ('00000000-0000-1000-0002-000000000010', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Fan starts on fire signal', 'pass_fail_na', NULL, NULL, NULL, TRUE, TRUE, 'Test fire alarm trigger - photo required', 10),
    ('00000000-0000-1000-0002-000000000011', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Fan start time', 'numeric', 'seconds', 0, 60, TRUE, FALSE, 'Time from signal to full speed (max 60s)', 11),
    ('00000000-0000-1000-0002-000000000012', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Fan RPM at full speed', 'numeric', 'RPM', NULL, NULL, TRUE, FALSE, 'Measure using tachometer', 12),
    ('00000000-0000-1000-0002-000000000013', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Air velocity at extract', 'numeric', 'm/s', NULL, NULL, TRUE, FALSE, 'Measure with anemometer', 13),
    ('00000000-0000-1000-0002-000000000014', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Volume flow rate', 'numeric', 'm³/s', NULL, NULL, FALSE, FALSE, 'Calculate from velocity and duct area', 14),
    ('00000000-0000-1000-0002-000000000015', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Fan vibration level', 'numeric', 'mm/s', 0, 10, TRUE, FALSE, 'Measure bearing vibration', 15),
    ('00000000-0000-1000-0002-000000000016', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Motor temperature', 'numeric', '°C', NULL, NULL, FALSE, FALSE, 'Check motor is not overheating', 16),
    ('00000000-0000-1000-0002-000000000017', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Fan belt condition', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Check for wear, tension, alignment', 17),
    ('00000000-0000-1000-0002-000000000018', '00000000-0000-0000-1000-000000000002', 'Extract Fan', 'Fan impeller condition', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Check for damage or buildup', 18),

    -- Inverter/VFD
    ('00000000-0000-1000-0002-000000000020', '00000000-0000-0000-1000-000000000002', 'Inverter/VFD', 'VFD display shows no faults', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Check for error codes', 20),
    ('00000000-0000-1000-0002-000000000021', '00000000-0000-0000-1000-000000000002', 'Inverter/VFD', 'VFD output frequency', 'numeric', 'Hz', NULL, NULL, TRUE, FALSE, 'Record at full speed', 21),
    ('00000000-0000-1000-0002-000000000022', '00000000-0000-0000-1000-000000000002', 'Inverter/VFD', 'VFD cooling fan operational', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Check internal cooling', 22),

    -- Pressure Differential
    ('00000000-0000-1000-0002-000000000030', '00000000-0000-0000-1000-000000000002', 'Pressure Testing', 'Shaft pressure differential', 'numeric', 'Pa', NULL, NULL, TRUE, FALSE, 'Measure pressure across lobby door', 30),
    ('00000000-0000-1000-0002-000000000031', '00000000-0000-0000-1000-000000000002', 'Pressure Testing', 'Door opening force', 'numeric', 'N', 0, 100, FALSE, FALSE, 'Force required to open lobby door (max 100N)', 31),

    -- Inlet Dampers
    ('00000000-0000-1000-0002-000000000040', '00000000-0000-0000-1000-000000000002', 'Inlet Dampers', 'All inlet dampers open on fire signal', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Test each damper operation', 40),
    ('00000000-0000-1000-0002-000000000041', '00000000-0000-0000-1000-000000000002', 'Inlet Dampers', 'Damper actuators functional', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Check motorised operation', 41),

    -- Control Panel
    ('00000000-0000-1000-0002-000000000050', '00000000-0000-0000-1000-000000000002', 'Control Panel', 'Panel power indicator lit', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Mains power LED', 50),
    ('00000000-0000-1000-0002-000000000051', '00000000-0000-0000-1000-000000000002', 'Control Panel', 'Battery backup voltage', 'numeric', 'V', NULL, NULL, TRUE, FALSE, 'Measure backup battery voltage', 51),
    ('00000000-0000-1000-0002-000000000052', '00000000-0000-0000-1000-000000000002', 'Control Panel', 'No fault indicators showing', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Check for fault LEDs', 52),
    ('00000000-0000-1000-0002-000000000053', '00000000-0000-0000-1000-000000000002', 'Control Panel', 'Fire alarm interface functional', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Test FA panel communication', 53),
    ('00000000-0000-1000-0002-000000000054', '00000000-0000-0000-1000-000000000002', 'Control Panel', 'Manual override functional', 'pass_fail_na', NULL, NULL, NULL, TRUE, FALSE, 'Test manual start/stop', 54),

    -- Documentation
    ('00000000-0000-1000-0002-000000000060', '00000000-0000-0000-1000-000000000002', 'Documentation', 'O&M manual on site', 'pass_fail_na', NULL, NULL, NULL, FALSE, FALSE, 'Check availability of documentation', 60),
    ('00000000-0000-1000-0002-000000000061', '00000000-0000-0000-1000-000000000002', 'Documentation', 'Previous service records reviewed', 'pass_fail_na', NULL, NULL, NULL, FALSE, FALSE, 'Review maintenance history', 61),
    ('00000000-0000-1000-0002-000000000062', '00000000-0000-0000-1000-000000000002', 'Documentation', 'Additional notes', 'text', NULL, NULL, NULL, FALSE, FALSE, 'Any other observations', 62);
