-- OPTIONAL: point menu rows at the photos in the uploads/ folder.
-- Matches on the dish name; edit the LIKE patterns to suit your menu.
UPDATE menu_items SET image_url = 'uploads/burger.jpg'    WHERE item_name LIKE '%burger%';
UPDATE menu_items SET image_url = 'uploads/chicken.jpg'   WHERE item_name LIKE '%chicken%' AND item_name NOT LIKE '%burger%';
UPDATE menu_items SET image_url = 'uploads/chocolate.jpg' WHERE item_name LIKE '%chocolate%' OR item_name LIKE '%cake%';
UPDATE menu_items SET image_url = 'uploads/fries.jpg'     WHERE item_name LIKE '%fries%' OR item_name LIKE '%chips%';
UPDATE menu_items SET image_url = 'uploads/juice.jpg'     WHERE item_name LIKE '%juice%';
UPDATE menu_items SET image_url = 'uploads/pilau.jpg'     WHERE item_name LIKE '%pilau%';
UPDATE menu_items SET image_url = 'uploads/samosa.jpg'    WHERE item_name LIKE '%samosa%';
UPDATE menu_items SET image_url = 'uploads/soda.jpg'      WHERE item_name LIKE '%soda%' OR item_name LIKE '%coke%' OR item_name LIKE '%pepsi%';
