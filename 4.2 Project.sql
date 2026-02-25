--Mason Ford

-- 1. Display every USERNAME and the lowest RATING they have left in a review.
SELECT u.username,
       MIN(r.rating) AS lowest_rating
FROM userbase u
JOIN reviews r ON u.userid = r.userid
GROUP BY u.username;


-- 2. Display every user’s EMAIL, QUESTION, and ANSWER.
SELECT u.email,
       s.question,
       s.answer
FROM userbase u
LEFT JOIN securityquestion s ON u.userid = s.userid;


-- 3. Display the FIRSTNAME, EMAIL, and WALLETFUNDS of every user that does not have a WISHLIST.
SELECT u.firstname,
       u.email,
       u.walletfunds
FROM userbase u
LEFT JOIN wishlist w ON u.userid = w.userid
WHERE w.userid IS NULL;


-- 4. Display every USERNAME and number of products they have ordered.
SELECT u.username,
       COUNT(o.productcode) AS products_ordered
FROM userbase u
LEFT JOIN orders o ON u.userid = o.userid
GROUP BY u.username;


-- 5. Display the age of any user who has ordered a product within the last 6 months.
SELECT DISTINCT
       u.username,
       FLOOR(MONTHS_BETWEEN(SYSDATE, u.birthday)/12) AS age
FROM userbase u
JOIN orders o ON u.userid = o.userid
WHERE o.purchasedate >= ADD_MONTHS(SYSDATE, -6);


-- 6. Display the USERNAME and BIRTHDAY of the user who has the highest friend count.
SELECT username, birthday
FROM (
    SELECT u.username,
           u.birthday,
           COUNT(f.friendid) AS friend_count
    FROM userbase u
    JOIN friendslist f ON u.userid = f.userid
    GROUP BY u.username, u.birthday
    ORDER BY friend_count DESC
)
WHERE ROWNUM = 1;


-- 7. Display the PRODUCTNAME, RELEASEDATE, PRICE, and DESCRIPTION for any product found in the WISHLIST table.
SELECT DISTINCT p.productname,
       p.releasedate,
       p.price,
       p.description
FROM productlist p
JOIN wishlist w ON p.productcode = w.productcode;


-- 8. Display the PRODUCTNAME, highest RATING, and number of reviews.
SELECT p.productname,
       MAX(r.rating) AS highest_rating,
       COUNT(*) AS review_count
FROM productlist p
JOIN reviews r ON p.productcode = r.productcode
GROUP BY p.productname
ORDER BY highest_rating DESC;


-- 9. Create a view for products with rating 5 or 1.
CREATE OR REPLACE VIEW vw_extreme_ratings AS
SELECT p.productname,
       p.genre,
       r.rating
FROM productlist p
JOIN reviews r ON p.productcode = r.productcode
WHERE r.rating IN (1,5)
ORDER BY r.rating ASC;


-- 10. Display the count of products ordered, grouped by GENRE.
SELECT p.genre,
       COUNT(o.productcode) AS products_ordered
FROM productlist p
JOIN orders o ON p.productcode = o.productcode
GROUP BY p.genre
ORDER BY p.genre;


-- 11. Create a view that displays each PUBLISHER, the average PRICE, and sum of HOURSPLAYED.
CREATE OR REPLACE VIEW vw_publisher_stats AS
SELECT p.publisher,
       AVG(p.price) AS avg_price,
       SUM(ul.hoursplayed) AS total_hoursplayed
FROM productlist p
LEFT JOIN userlibrary ul ON p.productcode = ul.productcode
GROUP BY p.publisher;


-- 12. Display the sum of money spent on products and their corresponding PUBLISHER.
SELECT p.publisher,
       SUM(o.price) AS total_spent
FROM orders o
JOIN productlist p ON o.productcode = p.productcode
GROUP BY p.publisher
ORDER BY total_spent DESC;


-- 13. Display TICKETID, USERNAME, EMAIL, and ISSUE for NEW or IN PROGRESS tickets.
SELECT s.ticketid,
       u.username,
       s.email,
       s.issue
FROM usersupport s
LEFT JOIN userbase u ON s.email = u.email
WHERE s.status IN ('NEW','IN PROGRESS')
ORDER BY s.dateupdated DESC;


-- 14. Display USERNAME and count of TICKETID submitted.
SELECT u.username,
       COUNT(s.ticketid) AS ticket_count
FROM userbase u
LEFT JOIN usersupport s ON u.email = s.email
GROUP BY u.username;


-- 15. Display USERID and EMAIL of users whose email contains FIRSTNAME or LASTNAME.
SELECT userid,
       email
FROM userbase
WHERE LOWER(email) LIKE '%' || LOWER(firstname) || '%'
   OR LOWER(email) LIKE '%' || LOWER(lastname) || '%';


-- 16. Display EMAIL from NEW or IN PROGRESS tickets not saved in USERBASE.
SELECT DISTINCT s.email
FROM usersupport s
LEFT JOIN userbase u ON s.email = u.email
WHERE u.email IS NULL
AND s.status IN ('NEW','IN PROGRESS');


-- 17. Display TICKETID, FIRSTNAME, LASTNAME, USERNAME if USERNAME appears in ISSUE.
SELECT s.ticketid,
       u.firstname,
       u.lastname,
       u.username
FROM usersupport s
JOIN userbase u
ON LOWER(s.issue) LIKE '%' || LOWER(u.username) || '%';


-- 18. Display USERNAME and PASSWORD associated with EMAIL in support tickets.
SELECT u.username,
       u.password
FROM userbase u
JOIN usersupport s ON u.email = s.email;


-- 19. Create view for recent penalties within last month.
CREATE OR REPLACE VIEW vw_recent_penalties AS
SELECT u.username,
       i.dateassigned,
       i.penalty
FROM infractions i
JOIN userbase u ON i.userid = u.userid
WHERE i.penalty IS NOT NULL
AND i.dateassigned >= ADD_MONTHS(SYSDATE, -1);


-- 20. Display USERNAME and EMAIL of users at least 18 and no infraction in last 4 months.
SELECT u.username,
       u.email
FROM userbase u
WHERE FLOOR(MONTHS_BETWEEN(SYSDATE, u.birthday)/12) >= 18
AND u.userid NOT IN (
    SELECT userid
    FROM infractions
    WHERE dateassigned >= ADD_MONTHS(SYSDATE, -4)
);


-- 21. Display USERNAME, DATEASSIGNED, and full guideline name.
SELECT u.username,
       i.dateassigned,
       c.rulenum || ' ' || c.title AS full_guideline
FROM infractions i
JOIN userbase u ON i.userid = u.userid
JOIN communityrules c ON i.rulenum = c.rulenum;


-- 22. Display USERID, USERNAME, EMAIL, and sum of SEVERITYPOINT each user received.
SELECT u.userid,
       u.username,
       u.email,
       SUM(c.severitypoint) AS total_severity_points
FROM userbase u
LEFT JOIN infractions i ON u.userid = i.userid
LEFT JOIN communityrules c ON i.rulenum = c.rulenum
GROUP BY u.userid, u.username, u.email;


-- 23. Display TITLE, DESCRIPTION, and PENALTY for all infractions assigned.
SELECT c.title,
       c.description,
       i.penalty
FROM infractions i
JOIN communityrules c ON i.rulenum = c.rulenum;


-- 24. Display USERNAME and count of infractions for users with at least 15 violations.
SELECT u.username,
       COUNT(i.infractionid) AS infraction_count
FROM userbase u
JOIN infractions i ON u.userid = i.userid
GROUP BY u.username
HAVING COUNT(i.infractionid) >= 15;