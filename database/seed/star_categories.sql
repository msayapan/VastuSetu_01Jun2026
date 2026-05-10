-- ─────────────────────────────────────────────────────────────────
-- VastuSetu — Star Categories seed data (5-Star Trust Model)
-- Inserts the 5 reference rows into VSStarCategoriesTbl.
-- Equal weighting (0.200 each) until product team tunes weights.
-- ─────────────────────────────────────────────────────────────────

USE vs_reward;

INSERT IGNORE INTO VSStarCategoriesTbl
    (category_code, category_name, description, display_order, weight, is_active)
VALUES
('BUILDING_QUALITY', 'Building Quality',
 'Quality of construction, materials, design, finishes, and structural integrity.',
 1, 0.200, 1),
('SERVICE_QUALITY',  'Service Quality',
 'Post-sale support, response time to issues, communication, and after-handover service.',
 2, 0.200, 1),
('LOCATION',         'Location',
 'Neighborhood quality, connectivity, proximity to amenities (schools, hospitals, transport, offices).',
 3, 0.200, 1),
('PRICE_VALUE',      'Price Value',
 'Fairness of price relative to market, no hidden charges, and clarity of payment plan.',
 4, 0.200, 1),
('TRANSPARENCY',     'Transparency',
 'Honest disclosure, complete documentation, RERA compliance, and clarity of agreements.',
 5, 0.200, 1);
