--Reviews for Top 3 Cancelled Products

SELECT
    p.product_id,
    r.review_comment_message
FROM
    products as p
INNER JOIN
    order_items as oi on oi.product_id = p.product_id
INNER JOIN
    orders as o on o.order_id = oi.order_id
INNER JOIN
    reviews as r on r.order_id = o.order_id
WHERE
    p.product_id IN
    ('ee54bc9ad38ada9c4692f91362601c9e', '7d4f932dd4fa16256c20de073329eacc',
    '3db0b74faf0d26a6b252528659d6b849', 'ed08ea04c92f5f434c2362f7310fb328'
    '59c6d60f81179f563785a48de25532b9', '8397dc503d1a0c2ac7422701884de5a6',
    'c3a52053718435a35e070b991ff546ec', '3ea32f63a6aaf8d467e543dedf434ee7',
    '99b4367cf2228c8a86922a0649bee6b8', '5c3eaf54e8ee5d5378765ff16df7640b',
    '66b1f09e746c05761bcaccf6339bde8d', '1c42962612d557f85753b24c2b97070f',
    '75f3ef6a5cb0f2d5aeef15925f0ccf69', '49f19939bc5c8639e06c36d3bf01ee98',
    '1b43b0a6105ffaa6dae01356daec2657')
ORDER BY
    p.product_id;