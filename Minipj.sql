create database social_network;
use social_network;

-- bảng users
create table users (
    user_id int auto_increment primary key,
    username varchar(50) not null unique,
    password varchar(255) not null,
    email varchar(100) not null unique,
    created_at timestamp default current_timestamp
);

-- bảng posts
create table posts (
    post_id int auto_increment primary key,
    user_id int,
    content text,
    created_at timestamp default current_timestamp,
    foreign key (user_id) references users(user_id) on delete cascade
);

-- bảng likes
create table likes (
    like_id int auto_increment primary key,
    post_id int,
    user_id int,
    created_at timestamp default current_timestamp,
    foreign key (post_id) references posts(post_id) on delete cascade,
    foreign key (user_id) references users(user_id) on delete cascade
);

-- bảng comments
create table comments (
    comment_id int auto_increment primary key,
    post_id int,
    user_id int,
    content text,
    created_at timestamp default current_timestamp,
    foreign key (post_id) references posts(post_id) on delete cascade,
    foreign key (user_id) references users(user_id) on delete cascade
);

-- bảng friends
create table friends (
    user_id int,
    friend_id int,
    status varchar(20), -- pending, accepted, rejected
    primary key (user_id, friend_id),
    foreign key (user_id) references users(user_id) on delete cascade,
    foreign key (friend_id) references users(user_id) on delete cascade
);

-- chỉ mục bắt buộc
create index idx_posts_created_at on posts(created_at);
-- View 1: Hồ sơ người dùng an toàn
create view view_user_info as
select user_id, username, email, created_at
from users;
-- View 2: Thống kê tương tác bài viết
create view view_post_statistics as
select p.post_id, u.username,
       count(distinct l.like_id) as total_likes,
       count(distinct c.comment_id) as total_comments
from posts p
join users u on p.user_id = u.user_id
left join likes l on p.post_id = l.post_id
left join comments c on p.post_id = c.post_id
group by p.post_id, u.username;

delimiter //
create procedure sp_add_user(
    in p_username varchar(50),
    in p_password varchar(255),
    in p_email varchar(100)
)
begin
    if exists (select 1 from users where email = p_email) then
        signal sqlstate '45000'
        set message_text = 'Email đã được sử dụng';
    else
        insert into users(username, password, email)
        values (p_username, p_password, p_email);
    end if;
end //
delimiter ;

delimiter //
create procedure sp_create_post(
    in p_user_id int,
    in p_content text,
    out p_new_post_id int
)
begin
    insert into posts(user_id, content) values (p_user_id, p_content);
    set p_new_post_id = last_insert_id();
end //
delimiter ;

delimiter //
create procedure sp_get_friends(
    in p_user_id int,
    in p_limit int,
    in p_offset int
)
begin
    select u.user_id, u.username, u.email
    from friends f
    join users u on f.friend_id = u.user_id
    where f.user_id = p_user_id and f.status = 'accepted'
    limit p_limit offset p_offset;
end //
delimiter ;

-- 3 người dùng
insert into users(username,password,email) values
('alice','pass123','alice@mail.com'),
('bob','pass123','bob@mail.com'),
('charlie','pass123','charlie@mail.com');

-- 3 bài viết
insert into posts(user_id,content) values
(1,'Hello world!'),
(2,'Learning SQL is fun'),
(3,'My first post here');

-- tương tác
insert into likes(post_id,user_id) values
(1,2),(1,3),(2,1);

insert into comments(post_id,user_id,content) values
(1,2,'Nice post!'),
(2,3,'Agree with you'),
(3,1,'Welcome!');

-- kết bạn
insert into friends(user_id,friend_id,status) values
(1,2,'accepted'),
(1,3,'accepted'),
(2,3,'pending');
