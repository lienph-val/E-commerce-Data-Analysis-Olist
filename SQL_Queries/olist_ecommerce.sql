-- THÔNG TIN VỀ DATASET
-- Bảng thông tin đơn hàng tổng quan: olist_orders_dataset 
-- Chứa thông tin trạng thái của đơn hàng, thời gian đặt hàng, thời gian shipper giao tới nơi.

-- Bảng thông tin chi tiết của các món hàng (items trong orders): olist_order_items_dataset
-- Do một đơn hàng có thể có nhiều món. Bảng này liệt kê chi tiết từng món đồ được mua, giá trị là bao nhiêu, tiền ship là bao nhiêu?

-- Bảng thông tin sản phẩm: olist_products_dataset
-- Chứa thông tin về món đồ, sản phẩm: Thuộc danh mục nào, kích thước, cân nặng

-- Bảng thông tin khách hàng: olist_customers_dataset
-- Cho biết khách hàng sống ở đâu,...

-- Bảng thanh toán: olist_order_payments_dataset
-- Ghi nhận cách trả tiền (thẻ tín dụng, ví điện tử, tiền mặt) và trả góp bao nhiêu tháng

ALTER TABLE ecommerce_db.olist_customers_dataset
ADD PRIMARY KEY (customer_id);

ALTER TABLE ecommerce_db.olist_products_dataset
ADD PRIMARY KEY (product_id);

ALTER TABLE ecommerce_db.olist_orders_dataset
ADD PRIMARY KEY (order_id),
ADD CONSTRAINT fk_order_customer 
    FOREIGN KEY (customer_id) REFERENCES ecommerce_db.olist_customers_dataset(customer_id);

ALTER TABLE ecommerce_db.olist_order_payments_dataset
ADD PRIMARY KEY (order_id, payment_sequential),
ADD CONSTRAINT fk_payment_order 
    FOREIGN KEY (order_id) REFERENCES ecommerce_db.olist_orders_dataset(order_id);


-- 1. Doanh thu và số lượng đơn hàng theo category sản phẩm (Top 10)
select products.product_category_name as category_name, count(distinct items.order_id) as total_orders, sum(items.price) as totalValue 
from ecommerce_db.olist_order_items_dataset as items
join ecommerce_db.olist_products_dataset as products on items.product_id = products.product_id
where products.product_category_name is not null 
group by products.product_category_name
order by totalValue desc
limit 10;

-- 2. Tình trạng giao hàng (Có bao nhiêu đơn hàng thành công, có bao nhiêu đơn hủy?)
select order_status, count(order_id) as total_orders
from ecommerce_db.olist_orders_dataset 
group by order_status
order by total_orders desc;

-- 3. Khách hàng thích thanh toán bằng hình thức nào nhất?
select payment_type, count(order_id) as total_transactions, sum(payment_value) as total_revenue
from ecommerce_db.olist_order_payments_dataset 
group by payment_type 
order by total_revenue desc;

-- 4. Khách hàng của sàn thương mại điện tử chủ yếu tập trung ở những bang nào?
select customer_state as state, count(customer_unique_id) as total_customers 
from ecommerce_db.olist_customers_dataset 
group by customer_state
order by total_customers desc;

-- 5. Xu hướng doanh thu 
select date_format(ood.order_purchase_timestamp, '%Y-%m') as month,
	round(sum(oopd.payment_value), 2) as revenue 
from ecommerce_db.olist_order_payments_dataset oopd 
join ecommerce_db.olist_orders_dataset ood on oopd.order_id = ood.order_id 
where ood.order_status = 'delivered'
group by month
order by month;

-- 6. Trung bình mỗi đơn hàng, khách chi bao nhiêu tiền?
select round(avg(payment_value),2) avg_order_value
from ecommerce_db.olist_order_payments_dataset;

-- 7. Bang nào có doanh thu cao nhất?
select ocd.customer_state as state, sum(oopd.payment_value) as totalValue
from ecommerce_db.olist_customers_dataset ocd 
join ecommerce_db.olist_orders_dataset ood on ocd.customer_id = ood.customer_id 
join ecommerce_db.olist_order_payments_dataset oopd on ood.order_id = oopd.order_id 
group by state 
order by totalValue desc 
limit 10;

-- 8. Khách hàng nào mua nhiều lần
select ocd.customer_unique_id, count(ood.order_id) as total_orders 
from ecommerce_db.olist_customers_dataset ocd 
join ecommerce_db.olist_orders_dataset ood on ocd.customer_id = ood.customer_id 
group by ocd.customer_unique_id 
having count(ood.order_id) > 1 
order by total_orders desc;

-- 9. Trung bình giao hàng mất bao nhiêu ngày? 
select round(avg(datediff(order_delivered_customer_date, order_purchase_timestamp)), 2) as avg_delivered_days 
from ecommerce_db.olist_orders_dataset 
where order_status = 'delivered';






