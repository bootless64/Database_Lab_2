use shop_exam;
select e.employee_id,CONCAT(e.first_name, ' ' ,e.last_name) as employee_name,e.job_title,
case
    when e.manager_id is null then '-'
    else CONCAT(m.first_name, ' ' , m.last_name)
End as manager_name,e.salary,
case
    when e.manager_id is null then 'خیر'
    when e.salary> m.salary then 'بله'
    else 'خیر'
end as earns_more_than_manager
from employees  as e left join employees as m on e.manager_id=m.manager_id where e.is_active=1 order by e.employee_id ASC;