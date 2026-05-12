create database er_monitoring_db;
use er_monitoring_db;

-- THAO TÁC 1: TẠO BẢNG
create table Patients(
    Patient_ID char(5) primary key,
    Full_Name varchar(100) not null,
    Admission_Time datetime default current_timestamp
);

create table Vitals_Logs(
    Log_ID int primary key auto_increment,
    Patient_ID char(5),
    Heart_Rate int check (Heart_Rate > 0),
    Blood_Pressure varchar(20),
    Record_Time datetime default current_timestamp,

    foreign key (Patient_ID)
        references Patients(Patient_ID)
);

insert into Patients(Patient_ID, Full_Name)
values
('BN001', 'Nguyen Van A'),
('BN002', 'Tran Thi B'),
('BN003', 'Le Van C');

insert into Vitals_Logs(Patient_ID, Heart_Rate, Blood_Pressure, Record_Time)
values
('BN001', 80, '120/80', '2026-05-12 08:00:00'),
('BN001', 130, '150/95', '2026-05-12 09:00:00'),
('BN002', 45, '90/60', '2026-05-12 09:10:00');

-- THAO TÁC 2: TẠO COMPOSITE INDEX
create index idx_patient_record
on Vitals_Logs(Patient_ID, Record_Time);

-- THAO TÁC 3: TẠO VIEW DASHBOARD
create view ER_Dashboard_View as

select
    p.Patient_ID,
    p.Full_Name,
    p.Admission_Time,

    ifnull(v.Heart_Rate, 'Pending') as Heart_Rate,

    ifnull(v.Blood_Pressure, 'Pending') as Blood_Pressure,

    v.Record_Time,

    case
        when v.Heart_Rate > 120
             or v.Heart_Rate < 50
        then 'CRITICAL'

        when v.Heart_Rate is null
        then 'Pending'

        else 'STABLE'
    end as Urgency_Level

from Patients p

left join Vitals_Logs v
on p.Patient_ID = v.Patient_ID

where v.Record_Time = (
    select max(v2.Record_Time)
    from Vitals_Logs v2
    where v2.Patient_ID = p.Patient_ID
)

or v.Record_Time is null;

select * from ER_Dashboard_View;

-- THAO TÁC 4: KIỂM TRA BẢO MẬT
-- Thử UPDATE trên View
update ER_Dashboard_View
set Heart_Rate = 200
where Patient_ID = 'BN001';

-- Thử INSERT trên View
insert into ER_Dashboard_View(
    Patient_ID,
    Full_Name
)
values(
    'BN004',
    'Pham Van D'
);