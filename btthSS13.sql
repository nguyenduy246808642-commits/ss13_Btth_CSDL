-- Trigger phù hợp:
-- BEFORE INSERT
-- Vì sao?

-- -- Vì hệ thống cần:

-- kiểm tra ví trước khi dữ liệu được lưu
-- từ chối giao dịch nếu không hợp lệ
-- tự động gán actual_price

-- Nếu dùng AFTER INSERT:

-- dữ liệu đã được thêm rồi mới kiểm tra
-- khó rollback hơn
-- có thể gây dữ liệu sai


delimiter $$

create trigger AutoDeductWallet
before insert on Service_Usages
for each row
begin

    declare v_price decimal(10,2);
    declare v_balance decimal(10,2);
    declare v_status varchar(20);

    -- Lấy giá dịch vụ
    select price
    into v_price
    from Services
    where service_id = new.service_id;

    -- Gán giá thực tế vào bảng Service_Usages
    set new.actual_price = v_price;

    -- Lấy thông tin ví bệnh nhân
    select balance, status
    into v_balance, v_status
    from Wallets
    where patient_id = new.patient_id;

    -- Kiểm tra ví có bị khóa không
    if v_status = 'Inactive' then
        signal sqlstate '45000'
        set message_text = 'Thất bại: Ví trả trước đang bị khóa';
    end if;

    -- Kiểm tra số dư
    if v_balance < v_price then
        signal sqlstate '45000'
        set message_text = 'Thất bại: Số dư ví không đủ để thanh toán';
    end if;

    -- Trừ tiền
    update Wallets
    set balance = balance - v_price
    where patient_id = new.patient_id;

end$$

delimiter ;

insert into Service_Usages(patient_id, service_id)
values (1, 1);

select *
from Wallets
where patient_id = 1;

insert into Service_Usages(patient_id, service_id)
values (2, 1);

insert into Service_Usages(patient_id, service_id)
values (3, 1);