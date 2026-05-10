-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — RERA States seed data
-- Inserts 28 Indian states + 8 Union Territories into VSReraStatesTbl.
-- RERA portal URLs verified May 2026 against official state portals
-- (sources: 7th CPC HRA classification + SurePass.io coverage docs +
-- India_Tier1_Cities_Statewise_with_RERA.xlsx).
-- ─────────────────────────────────────────────────────────────────

USE vs_shared;

-- Idempotent: only insert if state_code not already present
INSERT IGNORE INTO VSReraStatesTbl
    (state_code, state_name, state_type, rera_authority_name, rera_portal_url, api_provider, has_active_rera, is_active, notes)
VALUES
-- 28 States
('AP', 'Andhra Pradesh',         'STATE', 'AP-RERA',                      'https://rera.ap.gov.in/',                     'SurePass.io',     1, 1, 'AP RERA active'),
('AR', 'Arunachal Pradesh',      'STATE', 'Arunachal Pradesh RERA',       NULL,                                          'manual_scrape',   1, 1, 'Limited online portal availability'),
('AS', 'Assam',                  'STATE', 'Assam RERA',                   'https://rera.assam.gov.in/',                  'SurePass.io',     1, 1, NULL),
('BR', 'Bihar',                  'STATE', 'RERA Bihar (RERABIHAR)',       'https://rera.bihar.gov.in/',                  'SurePass.io',     1, 1, NULL),
('CT', 'Chhattisgarh',           'STATE', 'CG-RERA',                      'https://rera.cgstate.gov.in/',                'SurePass.io',     1, 1, NULL),
('GA', 'Goa',                    'STATE', 'Goa RERA',                     'https://rera.goa.gov.in/',                    'SurePass.io',     1, 1, NULL),
('GJ', 'Gujarat',                'STATE', 'GujRERA',                      'https://gujrera.gujarat.gov.in/',             'SurePass.io',     1, 1, 'Tier 1: Ahmedabad'),
('HR', 'Haryana',                'STATE', 'HARERA (Gurugram & Panchkula)','https://haryanarera.gov.in/',                 'SurePass.io',     1, 1, 'Tier 1: Gurugram, Faridabad'),
('HP', 'Himachal Pradesh',       'STATE', 'HP-RERA',                      'https://hprera.in/',                          'SurePass.io',     1, 1, NULL),
('JH', 'Jharkhand',              'STATE', 'Jharkhand RERA',               'https://rera.jharkhand.gov.in/',              'SurePass.io',     1, 1, NULL),
('KA', 'Karnataka',              'STATE', 'K-RERA',                       'https://rera.karnataka.gov.in/',              'SurePass.io',     1, 1, 'Tier 1: Bengaluru'),
('KL', 'Kerala',                 'STATE', 'K-RERA Kerala',                'https://rera.kerala.gov.in/',                 'SurePass.io',     1, 1, NULL),
('MP', 'Madhya Pradesh',         'STATE', 'RERA-MP',                      'https://rera.mp.gov.in/',                     'SurePass.io',     1, 1, NULL),
('MH', 'Maharashtra',            'STATE', 'MahaRERA',                     'https://maharera.maharashtra.gov.in/',        'SurePass.io',     1, 1, "Tier 1: Mumbai, Pune. India's most active RERA"),
('MN', 'Manipur',                'STATE', 'Manipur RERA',                 'https://manipurrera.in/',                     'manual_scrape',   1, 1, 'Limited project volume'),
('ML', 'Meghalaya',              'STATE', 'Meghalaya RERA',               NULL,                                          'manual_scrape',   1, 1, 'Notification stage'),
('MZ', 'Mizoram',                'STATE', 'Mizoram RERA',                 NULL,                                          'manual_scrape',   1, 1, 'Limited online presence'),
('NL', 'Nagaland',               'STATE', 'Nagaland RERA',                NULL,                                          'manual_scrape',   0, 1, 'No active RERA authority as of 2026'),
('OR', 'Odisha',                 'STATE', 'ORERA (Odisha RERA)',          'https://rera.odisha.gov.in/',                 'SurePass.io',     1, 1, NULL),
('PB', 'Punjab',                 'STATE', 'PunjabRERA',                   'https://rera.punjab.gov.in/',                 'SurePass.io',     1, 1, NULL),
('RJ', 'Rajasthan',              'STATE', 'RERA Rajasthan',               'https://rera.rajasthan.gov.in/',              'SurePass.io',     1, 1, NULL),
('SK', 'Sikkim',                 'STATE', 'Sikkim RERA',                  NULL,                                          'manual_scrape',   1, 1, 'Limited project volume'),
('TN', 'Tamil Nadu',             'STATE', 'TNRERA',                       'https://rera.tn.gov.in/',                     'SurePass.io',     1, 1, 'Tier 1: Chennai'),
('TG', 'Telangana',              'STATE', 'TG-RERA',                      'https://rera.telangana.gov.in/',              'SurePass.io',     1, 1, 'Tier 1: Hyderabad'),
('TR', 'Tripura',                'STATE', 'Tripura RERA',                 NULL,                                          'manual_scrape',   1, 1, NULL),
('UP', 'Uttar Pradesh',          'STATE', 'UP-RERA',                      'https://up-rera.in/',                         'SurePass.io',     1, 1, 'Tier 1: Noida, Ghaziabad'),
('UT', 'Uttarakhand',            'STATE', 'UK-RERA',                      'https://uk-rera.in/',                         'SurePass.io',     1, 1, NULL),
('WB', 'West Bengal',            'STATE', 'WB-RERA / WBHIRA',             'https://rera.wb.gov.in/',                     'SurePass.io',     1, 1, "Tier 1: Kolkata. WBHIRA struck down by SC 2021; now follows central RERA"),

-- 8 Union Territories
('AN', 'Andaman & Nicobar Islands', 'UT', 'A&N RERA',                     NULL,                                          'manual_scrape',   1, 1, 'UT — limited project volume'),
('CH', 'Chandigarh',             'UT',    'Chandigarh RERA',              'https://rera.chbonline.in/',                  'manual_scrape',   1, 1, 'UT'),
('DN', 'Dadra & Nagar Haveli and Daman & Diu', 'UT', 'DNH-DD RERA',       NULL,                                          'manual_scrape',   1, 1, 'Merged UT'),
('DL', 'Delhi (NCT)',            'UT',    'Delhi RERA',                   'https://rera.delhi.gov.in/',                  'SurePass.io',     1, 1, 'Tier 1: New Delhi'),
('JK', 'Jammu & Kashmir',        'UT',    'J&K RERA',                     'https://jkrera.jk.gov.in/',                   'manual_scrape',   1, 1, 'UT post-2019 reorganisation'),
('LA', 'Ladakh',                 'UT',    'Ladakh RERA',                  NULL,                                          'manual_scrape',   0, 1, 'No active RERA authority as of 2026'),
('LD', 'Lakshadweep',            'UT',    'Lakshadweep RERA',             NULL,                                          'manual_scrape',   0, 1, 'Minimal real estate activity'),
('PY', 'Puducherry',             'UT',    'Puducherry RERA',              'https://rera.py.gov.in/',                     'manual_scrape',   1, 1, 'UT');
