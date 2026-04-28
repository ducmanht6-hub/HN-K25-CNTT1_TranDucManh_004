drop database if exists e_bus_db;
-- tạo csdl 
create database e_bus_db;
use e_bus_db;
-- tạo bảng 
create table passengers(
	passenger_id varchar(5) primary key not null,
    full_name varchar(100) not null,
    phone varchar(15) not null unique,
    card_type varchar(50) not null,
    balance decimal(10,2) not null,
    join_date date not null
);

create table routes(
	route_id varchar(5) primary key not null,
    route_name varchar(100) not null,
    start_point varchar(100) not null,
    end_point varchar(100) not null,
    distance decimal(5,2) not null,
    base_fare decimal(10,2) not null
);

create table buses(
	bus_id varchar(5) primary key not null,
    plate_number varchar(15) not null unique,
    route_id varchar(5),
    capacity int not null,
    battery_level int not null,
    foreign key (route_id) references routes(route_id)
);

create table tickets(
	ticket_id int primary key not null,
    passenger_id varchar(5),
    bus_id varchar(5),
    tap_time datetime not null,
    status varchar(20) not null,
    foreign key(bus_id) references buses(bus_id),
    foreign key(passenger_id) references passengers(passenger_id)
);
-- nhập dữ liệu bảng 
insert into passengers
values
	('P01','Nguyễn Văn Hùng','0911222333','Student',50000,'2025-01-01'),
    ('P02','Lê Thị Mai','0988777666','Elder',100000,'2025-02-10'),
    ('P03','Trần Hoàng Long','0905444333','Normal',20000,'2025-03-05'),
    ('P04','Phạm Thu Thảo','0977111222','Student',30000,'2025-04-15');
    
insert into routes
values
	('R01','Tuyến E01','Bến xe Mỹ Đình','Công viên Thống Nhất',15.5,7000),
    ('R02','Tuyến E02','Hào Nam','Khu đô thị Ocean Park',22,9000),
    ('R03','Tuyến E03','Sân bay Nội Bài','Cầu Giấy',30,15000);
    
insert into buses
values
	('B01','29E-001.01','R01',45,85),
    ('B02','29E-002.15','R02',50,40),
    ('B03','29E-003.09','R03',45,15);
    
insert into tickets
values
	(1,'P01','B01','2025-11-10 07:15:00','Success'),
	(2,'P02','B02','2025-11-10 08:30:00','Success'),
    (3,'P03','B01','2025-11-11 17:45:00','Failed'),
    (4,'P01','B03','2025-11-12 06:00:00','Success');
-- Tuyến 'R02' tăng 10% 
update routes
set base_fare = base_fare * 1.1
where route_id = 'R02';
-- 'P03' từ 'Normal' lên 'Premium' 
update passengers
set card_type = 'Premium'
where passenger_id = 'P03';
-- xóa trạng thái 'Failed' 
delete from tickets where status = 'Failed';
-- ràng buộc battery_level
alter table buses
add constraint chk_battery
check (battery_level between 0 and 100);
-- giá trị mặc định Tickets là 'Success'.
alter table tickets
modify status varchar(20) default 'Success';
-- thêm cột gender 
alter table passengers
add gender varchar(10);
-- liệt kê distance > 20
select * from routes
where distance > 20;
-- thông tin dạng thẻ 'Student'
select full_name, phone from passengers
where card_type = 'Student';
-- battery_level giảm dần
select bus_id, plate_number, battery_level from buses
order by battery_level desc;
-- 3 giao dịch mới nhất 
select * from tickets
order by tap_time desc
limit 3;
-- bỏ qua tuyến đầu tiên và lấy 2 tuyến tiếp theo. 
select route_name, base_fare from routes
limit 2 offset 1;
-- Giảm 50% giá vé có điểm bắt đầu là 'Hào Nam'.
update routes
set base_fare = base_fare * 0.5
where start_point = 'Hào Nam';
-- start_point và end_point in hoa
update routes
set start_point = upper(start_point),
	end_point = upper(end_point);
-- xe buýt có mức pin bằng 0 và xử lý ràng buộc khóa ngoại.
delete from tickets
where bus_id in(select bus_id from buses where battery_level = 0);

delete from buses
where battery_level = 0;

