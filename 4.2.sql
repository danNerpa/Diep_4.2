--Dan

--Q1
select b.username,
        min(a.rating)
from reviews a,
    userbase b
where a.userid = b.userid
group by b.username;

--Q2
select a.email,
        b.question,
        b.answer
from userbase a,
    securityquestion b
where a.userid = b.userid;

--Q3
select a.firstname,
        a.email,
        a.walletfunds
from userbase a
    where not exists (
        select b.userid
        from wishlist b
        where a.userid in b.userid
    );

--Q4
select a.username,
        count(b.userid) as products_purchased
from userbase a
    right outer join orders b
        on a.userid = b.userid
group by a.username;

--Q5
select trunc(months_between(sysdate, u.birthday) / 12) as age,
        o.purchasedate
from userbase u
    right outer join orders o
    on u.userid = o.userid
where o.purchasedate > add_months(sysdate, -6);

--Q6
select u.username,
        u.birthday,
        count(f.friendid) as friend_count
from userbase u
    right outer join friendslist f
        on u.userid = f.userid
group by u.username, u.birthday;

--Q7
select p.productname,
        p.releasedate,
        p.price,
        p.description
from productlist p
    where exists (
        select 1
        from wishlist w
        where p.productcode = w.productcode
    );

--Q8
select p.productname,
    r.rating
from productlist p
    inner join reviews r
        on p.productcode = r.productcode
order by r.rating desc;

--Q9
select p.productname,
        p.genre,
        r.rating
from productlist p
    inner join reviews r
        on p.productcode = r.productcode
where rating = 1 or rating = 5
order by rating asc;

--Q10
select p.genre,
    count(o.productcode) as times_purchased
from orders o
    inner join productlist p
        on p.productcode = o.productcode
group by p.genre
order by p.genre asc;

--Q11
create or replace view view_games_hours_played as
select p.publisher,
    p.price,
    sum(u.hoursplayed) as total_hours_played
from productlist p
    inner join userlibrary u
        on p.productcode = u.productcode
group by p.publisher,
    p.price;

--Q12
select p.publisher,
    sum(o.price) as sum_of_money_spent
from productlist p
    inner join orders o
        on p.productcode = o.productcode
group by p.publisher;

--Q13
select us.ticketid,
    ub.username,
    us.email,
    us.issue
from usersupport us
    inner join userbase ub
        on us.email = ub.email
where us.status = 'NEW' or us.status = 'IN PROGRESS'
order by us.dateupdated;

--Q14
select ub.username,
    count(us.ticketid) as tickets_submitted
from userbase ub
    inner join usersupport us
        on ub.email = us.email
group by ub.username;

--Q15
select ub.userid,
    ub.email
from userbase ub
    where exists (
        select 1
        from usersupport us
        where ub.email = us.email
        and (ub.email like firstname || '%'
        or ub.email like '%' || firstname
        or ub.email like '%' || firstname || '%'
        or ub.email like lastname || '%'
        or ub.email like '%' || lastname
        or ub.email like '%' || lastname || '%')
    );

--Q16
select us.email
from usersupport us
    where not exists (
        select 1
        from userbase ub
        where us.email = ub.email
    );

--Q17
select us.ticketid,
    ub.firstname,
    ub.lastname,
    ub.username
from usersupport us
    inner join userbase ub
        on us.email = ub.email
where us.issue like '%' || ub.username || '%';

--Q18
select ub.username,
    ub.password
from userbase ub
    inner join usersupport us
        on ub.email = us.email;

--Q19
create or replace view view_penalties_last_6_months as
select ub.username,
    i.dateassigned,
    i.penalty
from userbase ub
    inner join infractions i
        on ub.userid = i.userid
        and i.penalty is not null
        and i.dateassigned > add_months(sysdate, -6);

--Q20
select ub.username,
    ub.email
from userbase ub
    inner join infractions i
        on ub.userid = i.userid
        and i.dateassigned < add_months(sysdate, -4)
where trunc(months_between(sysdate, ub.birthday) / 12) >= 18;

--Q21
select ub.username,
    i.dateassigned,
    (c.rulenum || ' ' || c.title) as GUIDELINE
from userbase ub
    inner join infractions i
        on ub.userid = i.userid
    inner join communityrules c
        on c.rulenum = i.rulenum;

--Q22
select ub.userid,
    ub.username,
    ub.email,
    sum(c.severitypoint) as accumulated_points
from userbase ub
    inner join infractions i
        on ub.userid = i.userid
    inner join communityrules c
        on c.rulenum = i.rulenum
group by ub.userid,
    ub.username,
    ub.email;

--Q23
select c.title,
    c.description,
    i.penalty
from communityrules c
    inner join infractions i
        on c.rulenum = i.rulenum;
       
--Q24
select ub.username,
    count(i.userid) as infraction_count
from userbase ub
    inner join infractions i
        on ub.userid = i.userid
having count(i.userid) > 15
group by ub.username;