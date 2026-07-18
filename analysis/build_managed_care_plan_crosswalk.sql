/*
Question: How should current Medi-Cal medical-plan names be resolved once
          across enrollment, capitation-rate, and DMHC enforcement sources?
Tables: v_medi_cal_managed_care_enrollment, v_medi_cal_capitation_rates,
        dmhc_enforcement_actions; writes d_managed_care_plans and
        d_managed_care_plan_names
Date: 2026-07-18

This is a narrow domain crosswalk, separate from the shared vendor/recipient
entity crosswalk. Every mapping below is explicit. It covers current medical
managed-care plans; dental plans and most PACE organizations are excluded from
the first scoring model because their benefits and rates are not comparable.
*/

CREATE TABLE IF NOT EXISTS d_managed_care_plans (
    plan_key VARCHAR PRIMARY KEY,
    canonical_name VARCHAR NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS d_managed_care_plan_names (
    source_table VARCHAR NOT NULL,
    raw_name VARCHAR NOT NULL,
    plan_key VARCHAR NOT NULL,
    match_method VARCHAR NOT NULL,
    confidence DOUBLE NOT NULL,
    relationship_note VARCHAR,
    PRIMARY KEY (source_table, raw_name)
);

DELETE FROM d_managed_care_plan_names;
DELETE FROM d_managed_care_plans;

INSERT INTO d_managed_care_plans VALUES
    ('alameda_alliance', 'Alameda Alliance for Health'),
    ('anthem_blue_cross', 'Anthem Blue Cross'),
    ('blue_shield_promise', 'Blue Shield of California Promise Health Plan'),
    ('caloptima', 'CalOptima'),
    ('calviva', 'CalViva Health'),
    ('cencal', 'CenCal Health'),
    ('central_ca_alliance', 'Central California Alliance for Health'),
    ('community_health_group', 'Community Health Group'),
    ('contra_costa', 'Contra Costa Health Plan'),
    ('gold_coast', 'Gold Coast Health Plan'),
    ('health_net', 'Health Net Community Solutions'),
    ('imperial_valley', 'Community Health Plan of Imperial Valley'),
    ('inland_empire', 'Inland Empire Health Plan'),
    ('kaiser', 'Kaiser Permanente'),
    ('kern', 'Kern Health Systems'),
    ('la_care', 'L.A. Care Health Plan'),
    ('molina', 'Molina Healthcare of California'),
    ('partnership', 'Partnership HealthPlan of California'),
    ('san_francisco', 'San Francisco Health Plan'),
    ('san_joaquin', 'Health Plan of San Joaquin'),
    ('san_mateo', 'Health Plan of San Mateo'),
    ('santa_clara_family', 'Santa Clara Family Health Plan'),
    ('scan', 'SCAN Health Plan');

CREATE OR REPLACE TEMP TABLE _enrollment_base_map AS
SELECT * FROM (VALUES
    ('Alameda Alliance for Health', 'alameda_alliance'),
    ('Alameda Alliance for Hlth', 'alameda_alliance'),
    ('Anthem Blue Cross', 'anthem_blue_cross'),
    ('Anthem Blue Cross (CMC)', 'anthem_blue_cross'),
    ('Anthem Blue Cross (Care More) CCI', 'anthem_blue_cross'),
    ('Anthem Blue Cross Cal MediConnect', 'anthem_blue_cross'),
    ('Anthem Blue Cross Partnership Plan', 'anthem_blue_cross'),
    ('Blue Cross San Diego GMC', 'anthem_blue_cross'),
    ('Blue Shield of California Promise', 'blue_shield_promise'),
    ('Blue Shield of California Promise (CMC)', 'blue_shield_promise'),
    ('Blue Shield of California Promise Health Plan', 'blue_shield_promise'),
    ('CalOPTIMA', 'caloptima'),
    ('CalOPTIMA CCI', 'caloptima'),
    ('CalOptima', 'caloptima'),
    ('CalOptima (CMC)', 'caloptima'),
    ('CalViva Health', 'calviva'),
    ('CalViva Health Fresno', 'calviva'),
    ('CalViva Health Kings', 'calviva'),
    ('CalViva Health Madera', 'calviva'),
    ('CenCal - San Luis Obispo', 'cencal'),
    ('CenCal - Santa Barbara', 'cencal'),
    ('CenCal Health', 'cencal'),
    ('Central California Alliance for Health', 'central_ca_alliance'),
    ('Community Health Group', 'community_health_group'),
    ('Community Health Plan of Imperial Valley', 'imperial_valley'),
    ('Contra Costa Health Plan', 'contra_costa'),
    ('Gold Coast Health Plan', 'gold_coast'),
    ('Health Net Comm Solutions LA', 'health_net'),
    ('Health Net Comm Solutions SAC', 'health_net'),
    ('Health Net Community Solutions', 'health_net'),
    ('Health Net Community Solutions, Inc', 'health_net'),
    ('Health Net Community Solutions, Inc.', 'health_net'),
    ('Heath Net Community Solutions, Inc', 'health_net'),
    ('Inland Empire Health Plan', 'inland_empire'),
    ('Inland Emp Hlth Plan', 'inland_empire'),
    ('Kaiser Foundation Health Plan', 'kaiser'),
    ('Kaiser Permanente', 'kaiser'),
    ('Kern Health Systems', 'kern'),
    ('Kern Hlth Systems', 'kern'),
    ('L.A. Care Health Plan', 'la_care'),
    ('LA CARE', 'la_care'),
    ('LA CARE CCI', 'la_care'),
    ('Molina Healthcare', 'molina'),
    ('Molina Healthcare of California', 'molina'),
    ('Partnership Health Plan', 'partnership'),
    ('Partnership Health Plan of California', 'partnership'),
    ('Partnership HealthPlan of CA', 'partnership'),
    ('Partnership HealthPlan of California', 'partnership'),
    ('San Francisco Health Plan', 'san_francisco'),
    ('San Francisco Hlth Plan', 'san_francisco'),
    ('Health Plan of San Joaquin', 'san_joaquin'),
    ('Health Plan of San Mateo', 'san_mateo'),
    ('Santa Clara Family Health Plan', 'santa_clara_family'),
    ('Santa Clara Family Health Plan (CMC)', 'santa_clara_family'),
    ('Santa Clara Family Hlth', 'santa_clara_family'),
    ('Santa Clara Family Hlth CCI', 'santa_clara_family'),
    ('SCAN Health Plan', 'scan'),
    ('SCAN Hlth Plan', 'scan')
) AS t(base_name, plan_key);

INSERT INTO d_managed_care_plan_names
SELECT DISTINCT
    'v_medi_cal_managed_care_enrollment',
    e.plan_name,
    m.plan_key,
    'explicit_base_name_and_county_suffix',
    1.0,
    'Exact reviewed base name; trailing /County retained in raw alias'
FROM v_medi_cal_managed_care_enrollment e
JOIN _enrollment_base_map m
  ON regexp_replace(e.plan_name, '/[^/]+$', '') = m.base_name;

CREATE OR REPLACE TEMP TABLE _capitation_map AS
SELECT * FROM (VALUES
    ('Alameda Alliance for Health', 'alameda_alliance'),
    ('Anthem Blue Cross', 'anthem_blue_cross'),
    ('Blue Shield of California', 'blue_shield_promise'),
    ('CalOptima', 'caloptima'),
    ('CalViva Health', 'calviva'),
    ('CenCal Health', 'cencal'),
    ('Central California Alliance for Health', 'central_ca_alliance'),
    ('Community Health Group', 'community_health_group'),
    ('Community Health Plan Imperial Valley', 'imperial_valley'),
    ('Contra Costa Health Plan', 'contra_costa'),
    ('Gold Coast Health Plan', 'gold_coast'),
    ('Health Net of California', 'health_net'),
    ('Health Plan of San Joaquin', 'san_joaquin'),
    ('Health Plan of San Mateo', 'san_mateo'),
    ('Inland Empire Health Plan', 'inland_empire'),
    ('Kaiser Foundation HP', 'kaiser'),
    ('Kaiser Permanente', 'kaiser'),
    ('Kern Health Systems', 'kern'),
    ('LA Care HP', 'la_care'),
    ('Molina Healthcare', 'molina'),
    ('Partnership Health Plan of California', 'partnership'),
    ('San Francisco Health Plan', 'san_francisco'),
    ('Santa Clara Family HP', 'santa_clara_family')
) AS t(raw_name, plan_key);

INSERT INTO d_managed_care_plan_names
SELECT
    'v_medi_cal_capitation_rates',
    raw_name,
    plan_key,
    'explicit_rate_contract_name',
    1.0,
    'Reviewed capitation-plan name'
FROM _capitation_map;

CREATE OR REPLACE TEMP TABLE _dmhc_map AS
SELECT * FROM (VALUES
    ('Alameda Alliance For Health', 'alameda_alliance', 'case variant'),
    ('Blue Cross of California', 'anthem_blue_cross', 'Anthem legal/regulatory name'),
    ('Blue Cross of California Partnership Plan, Inc.', 'anthem_blue_cross', 'Medi-Cal partnership legal name'),
    ('Blue Shield of California Promise Health Plan', 'blue_shield_promise', 'plan-specific legal name; excludes parent California Physicians Service actions'),
    ('Orange County Health Authority', 'caloptima', 'public operating authority'),
    ('Community Health Group', 'community_health_group', 'exact plan name'),
    ('Contra Costa County Medical Services', 'contra_costa', 'county plan operator'),
    ('County of Ventura', 'gold_coast', 'county operator; review relationship when using facility-specific actions'),
    ('Health Net Community Solutions, Inc.', 'health_net', 'Medi-Cal legal entity'),
    ('Health Net of California, Inc.', 'health_net', 'related regulated plan entity'),
    ('San Joaquin County Health Commission', 'san_joaquin', 'public operating commission'),
    ('Inland Empire Health Plan', 'inland_empire', 'exact plan name'),
    ('Kaiser Foundation Health Plan, Inc.', 'kaiser', 'regulated legal entity'),
    ('Kern Health Systems', 'kern', 'exact plan name'),
    ('Local Initiative Health Authority for Los Angeles County', 'la_care', 'public operating authority'),
    ('Molina Healthcare of California', 'molina', 'regulated legal entity'),
    ('Partnership HealthPlan of California', 'partnership', 'case/spacing variant'),
    ('San Francisco Health Authority', 'san_francisco', 'public operating authority'),
    ('San Mateo Health Commission', 'san_mateo', 'public operating commission'),
    ('Santa Clara County Health Authority', 'santa_clara_family', 'public operating authority'),
    ('Scan Health Plan', 'scan', 'case variant')
) AS t(raw_name, plan_key, relationship_note);

INSERT INTO d_managed_care_plan_names
SELECT
    'dmhc_enforcement_actions',
    raw_name,
    plan_key,
    'explicit_legal_or_operator_relationship',
    1.0,
    relationship_note
FROM _dmhc_map;

SELECT
    source_table,
    COUNT(*) AS aliases,
    COUNT(DISTINCT plan_key) AS mapped_plans
FROM d_managed_care_plan_names
GROUP BY 1
ORDER BY 1;
