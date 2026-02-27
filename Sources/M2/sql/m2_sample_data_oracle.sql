/* ============================================================
   m2_sample_data_oracle.sql   –   Demo-Daten für Meilenstein 2
   ============================================================ */

----------------------------------------------------------------
-- 1)  BASIS
----------------------------------------------------------------
INSERT INTO "User"(name, username, email, study_program, semester)
VALUES ('Anna Schmidt', 'asmith', 'anna@uni.at', 'Informatik', 3);

INSERT INTO "User"(name, username, email, study_program, semester)
VALUES ('Bob Maier', 'bmaier', 'bob@uni.at', 'BWL', 1);

INSERT INTO "Group"(name, description)
VALUES ('DBS-Lerngruppe', 'Gemeinsames Üben für die DB-Prüfung');

INSERT INTO "CreateAction"(user_id, group_id, event_id)
VALUES (1, 1, NULL);

INSERT INTO "GroupMembership"(user_id, group_id) VALUES (1, 1);
INSERT INTO "GroupMembership"(user_id, group_id) VALUES (2, 1);

----------------------------------------------------------------
-- 2)  POSTS
----------------------------------------------------------------
-- Öffentlicher Post
INSERT INTO "Post"(author_id, visibility) VALUES (1, 'public');  -- id = 1
INSERT INTO "TextPost"(post_id, content)
VALUES (1, 'Hallo zusammen, willkommen im Netzwerk!');

-- Gruppen-Poll
INSERT INTO "Post"(author_id, group_id, visibility)
VALUES (1, 1, 'group');                                          -- id = 2
INSERT INTO "PollPost"(post_id, question)
VALUES (2, 'Wann sollen wir das nächste Lerntreffen machen?');

INSERT INTO "PollOption"(post_id, option_id, text)
VALUES (2, 1, 'Montag 18 Uhr');

INSERT INTO "PollOption"(post_id, option_id, text)
VALUES (2, 2, 'Dienstag 18 Uhr');

----------------------------------------------------------------
-- 3)  INTERAKTIONEN
----------------------------------------------------------------
INSERT INTO "Like"(user_id, post_id) VALUES (2, 1);

INSERT INTO "Comment"(post_id, author_id, content)
VALUES (1, 2, 'Cooles neues Netzwerk!');

INSERT INTO "Vote"(user_id, post_id, option_id)
VALUES (2, 2, 2);

----------------------------------------------------------------
-- 4)  EVENT
----------------------------------------------------------------
INSERT INTO "Event"(title, location, starts_at, short_description)
VALUES ('Lerntreffen #1',
        'Raum A-120',
        TO_TIMESTAMP('2025-05-15 18:00:00', 'YYYY-MM-DD HH24:MI:SS'),
        'Gemeinsam Aufgaben lösen');

INSERT INTO "CreateAction"(user_id, group_id, event_id)
VALUES (1, 1, 1);

INSERT INTO "Participate"(user_id, event_id, status)
VALUES (1, 1, 'going');

INSERT INTO "Participate"(user_id, event_id, status)
VALUES (2, 1, 'maybe');

----------------------------------------------------------------
-- 5)  DELETION-RULES  (Demonstration)
----------------------------------------------------------------
-- a) CASCADE bei Post            → Like + Comment verschwinden mit
DELETE FROM "Post" WHERE post_id = 1;

-- b) SET NULL bei Gruppe         → Posts behalten sich, Memberships weg
UPDATE "Post"
   SET visibility = 'public',
       group_id   = NULL
 WHERE group_id = 1;

DELETE FROM "Group" WHERE group_id = 1;

----------------------------------------------------------------
-- 6)  VIEW  &  Beispielabfrage
----------------------------------------------------------------
CREATE OR REPLACE VIEW v_post_overview AS
SELECT p.post_id,
       u.name AS author,
       p.visibility,
       COALESCE(l.like_cnt, 0) AS likes
FROM   "Post" p
JOIN   "User" u  ON u.user_id = p.author_id
LEFT   JOIN (
    SELECT post_id, COUNT(*) AS like_cnt
    FROM   "Like"
    GROUP  BY post_id
) l ON l.post_id = p.post_id;

-- Beispiel: Übersicht absteigend nach Like-Anzahl
SELECT *
FROM   v_post_overview
ORDER  BY likes DESC, post_id;
