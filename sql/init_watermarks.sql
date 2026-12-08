INSERT INTO audit.watermarks (table_name, last_updated)
VALUES
    ('customers', '1970-01-01'),
    ('addresses', '1970-01-01'),
    ('orders', '1970-01-01'),
    ('order_items', '1970-01-01'),
    ('payments', '1970-01-01')
ON CONFLICT (table_name) DO NOTHING;