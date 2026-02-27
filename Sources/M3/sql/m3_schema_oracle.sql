-------------------------------------------------------------------------------
--  m3_schema_oracle.sql
--  Meilenstein 3 – Komplettes Schema für Oracle 19c
-------------------------------------------------------------------------------

----------------------------------------------------------------
-- 1. Basisschema aus MS2
----------------------------------------------------------------

--#DDL
CREATE TABLE "User" (
    user_id        NUMBER GENERATED ALWAYS AS IDENTITY,
    name           VARCHAR2(100)  NOT NULL,
    username       VARCHAR2(50)   NOT NULL,
    email          VARCHAR2(100)  NOT NULL,
    study_program  VARCHAR2(100)  NOT NULL,
    semester       NUMBER(5)      CHECK (semester > 0) NOT NULL,
    created_at     TIMESTAMP      DEFAULT SYSTIMESTAMP NOT NULL,
    photo          VARCHAR2(255),
    CONSTRAINT pk_user           PRIMARY KEY (user_id),
    CONSTRAINT uq_user_username  UNIQUE (username),
    CONSTRAINT uq_user_email     UNIQUE (email)
);

--#DDL
CREATE TABLE "Group" (
    group_id    NUMBER GENERATED ALWAYS AS IDENTITY,
    created_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    name        VARCHAR2(100) NOT NULL,
    description VARCHAR2(500),
    CONSTRAINT pk_group       PRIMARY KEY (group_id),
    CONSTRAINT uq_group_name  UNIQUE (name)
);

--#DDL
CREATE TABLE "Event" (
    event_id          NUMBER GENERATED ALWAYS AS IDENTITY,
    title             VARCHAR2(100) NOT NULL,
    location          VARCHAR2(255) NOT NULL,
    starts_at         TIMESTAMP     NOT NULL,
    created_at        TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    short_description VARCHAR2(500),
    CONSTRAINT pk_event PRIMARY KEY (event_id)
);

--#DDL
CREATE TABLE "Post" (
    post_id    NUMBER GENERATED ALWAYS AS IDENTITY,
    author_id  NUMBER NOT NULL,
    group_id   NUMBER,
    created_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    visibility VARCHAR2(10) CHECK (visibility IN ('public','friends','group')) NOT NULL,
    CONSTRAINT pk_post        PRIMARY KEY (post_id),
    CONSTRAINT fk_post_user   FOREIGN KEY (author_id)
                              REFERENCES "User"(user_id)
                              ON DELETE CASCADE,
    CONSTRAINT fk_post_group  FOREIGN KEY (group_id)
                              REFERENCES "Group"(group_id)
                              ON DELETE SET NULL,
    CONSTRAINT ck_post_visgrp CHECK (
          (visibility = 'group'   AND group_id IS NOT NULL) OR
          (visibility IN ('public','friends') AND group_id IS NULL)
    )
);

--#DDL
CREATE TABLE "TextPost" (
    post_id NUMBER PRIMARY KEY,
    content CLOB NOT NULL,
    CONSTRAINT fk_textpost FOREIGN KEY (post_id)
                           REFERENCES "Post"(post_id)
                           ON DELETE CASCADE
);

--#DDL
CREATE TABLE "MediaPost" (
    post_id NUMBER PRIMARY KEY,
    media   VARCHAR2(255) NOT NULL,
    caption VARCHAR2(255),
    CONSTRAINT fk_mediapost FOREIGN KEY (post_id)
                            REFERENCES "Post"(post_id)
                            ON DELETE CASCADE
);

--#DDL
CREATE TABLE "PollPost" (
    post_id  NUMBER PRIMARY KEY,
    question VARCHAR2(255) NOT NULL,
    CONSTRAINT fk_pollpost FOREIGN KEY (post_id)
                           REFERENCES "Post"(post_id)
                           ON DELETE CASCADE
);

--#DDL
CREATE TABLE "PollOption" (
    post_id    NUMBER NOT NULL,
    option_id  NUMBER NOT NULL,
    text       VARCHAR2(255) NOT NULL,
    created_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_polloption PRIMARY KEY (post_id, option_id),
    CONSTRAINT fk_po_poll FOREIGN KEY (post_id)
                          REFERENCES "PollPost"(post_id)
                          ON DELETE CASCADE
);

--#DDL
CREATE TABLE "Comment" (
    comment_id NUMBER GENERATED ALWAYS AS IDENTITY,
    post_id    NUMBER NOT NULL,
    author_id  NUMBER NOT NULL,
    content    CLOB   NOT NULL,
    created_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_comment PRIMARY KEY (comment_id),
    CONSTRAINT fk_comm_post  FOREIGN KEY (post_id)
                              REFERENCES "Post"(post_id)
                              ON DELETE CASCADE,
    CONSTRAINT fk_comm_user  FOREIGN KEY (author_id)
                              REFERENCES "User"(user_id)
                              ON DELETE CASCADE
);

--#DDL
CREATE TABLE "Like" (
    user_id  NUMBER NOT NULL,
    post_id  NUMBER NOT NULL,
    liked_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_like      PRIMARY KEY (user_id, post_id),
    CONSTRAINT fk_like_user FOREIGN KEY (user_id)
                             REFERENCES "User"(user_id)
                             ON DELETE CASCADE,
    CONSTRAINT fk_like_post FOREIGN KEY (post_id)
                             REFERENCES "Post"(post_id)
                             ON DELETE CASCADE
);

--#DDL
CREATE TABLE "GroupMembership" (
    user_id   NUMBER NOT NULL,
    group_id  NUMBER NOT NULL,
    joined_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_gm PRIMARY KEY (user_id, group_id),
    CONSTRAINT fk_gm_user  FOREIGN KEY (user_id)
                            REFERENCES "User"(user_id)
                            ON DELETE CASCADE,
    CONSTRAINT fk_gm_group FOREIGN KEY (group_id)
                            REFERENCES "Group"(group_id)
                            ON DELETE CASCADE
);

--#DDL
CREATE TABLE "Participate" (
    user_id  NUMBER NOT NULL,
    event_id NUMBER NOT NULL,
    status   VARCHAR2(8) CHECK (status IN ('going','maybe','not going')) NOT NULL,
    CONSTRAINT pk_participate PRIMARY KEY (user_id, event_id),
    CONSTRAINT fk_part_user  FOREIGN KEY (user_id)
                              REFERENCES "User"(user_id)
                              ON DELETE CASCADE,
    CONSTRAINT fk_part_event FOREIGN KEY (event_id)
                              REFERENCES "Event"(event_id)
                              ON DELETE CASCADE
);

--#DDL
CREATE TABLE "Vote" (
    user_id   NUMBER NOT NULL,
    post_id   NUMBER NOT NULL,
    option_id NUMBER NOT NULL,
    CONSTRAINT pk_vote PRIMARY KEY (user_id, post_id, option_id),
    CONSTRAINT fk_vote_user   FOREIGN KEY (user_id)
                               REFERENCES "User"(user_id)
                               ON DELETE CASCADE,
    CONSTRAINT fk_vote_option FOREIGN KEY (post_id, option_id)
                               REFERENCES "PollOption"(post_id, option_id)
                               ON DELETE CASCADE,
    CONSTRAINT uq_vote_once UNIQUE (user_id, post_id)
);

--#DDL
CREATE TABLE "CreateAction" (
    create_id NUMBER GENERATED ALWAYS AS IDENTITY,
    user_id   NUMBER NOT NULL,
    group_id  NUMBER NOT NULL,
    event_id  NUMBER,
    CONSTRAINT pk_createaction PRIMARY KEY (create_id),
    CONSTRAINT fk_ca_user  FOREIGN KEY (user_id)
                            REFERENCES "User"(user_id)
                            ON DELETE CASCADE,
    CONSTRAINT fk_ca_group FOREIGN KEY (group_id)
                            REFERENCES "Group"(group_id)
                            ON DELETE CASCADE,
    CONSTRAINT fk_ca_event FOREIGN KEY (event_id)
                            REFERENCES "Event"(event_id)
                            ON DELETE CASCADE
);

--#DDL
CREATE TABLE "Friendship" (
    user_id1 NUMBER NOT NULL,
    user_id2 NUMBER NOT NULL,
    status   VARCHAR2(8) CHECK (status IN ('pending','accepted')) NOT NULL,
    CONSTRAINT ck_friendship_ord CHECK (user_id1 < user_id2),
    CONSTRAINT pk_friendship PRIMARY KEY (user_id1, user_id2),
    CONSTRAINT fk_fs_u1 FOREIGN KEY (user_id1)
                         REFERENCES "User"(user_id)
                         ON DELETE CASCADE,
    CONSTRAINT fk_fs_u2 FOREIGN KEY (user_id2)
                         REFERENCES "User"(user_id)
                         ON DELETE CASCADE
);

----------------------------------------------------------------
-- 2. MS3-Erweiterungen: Interests und UserInterest
----------------------------------------------------------------

--#DDL
CREATE TABLE "Interest" (
    interest_id NUMBER GENERATED ALWAYS AS IDENTITY,
    name        VARCHAR2(100) NOT NULL,
    CONSTRAINT pk_interest PRIMARY KEY (interest_id),
    CONSTRAINT uq_interest UNIQUE (name)
);

--#DDL
CREATE TABLE "UserInterest" (
    user_id     NUMBER NOT NULL,
    interest_id NUMBER NOT NULL,
    CONSTRAINT pk_userinterest PRIMARY KEY (user_id, interest_id),
    CONSTRAINT fk_ui_user  FOREIGN KEY (user_id)
                            REFERENCES "User"(user_id)
                            ON DELETE CASCADE,
    CONSTRAINT fk_ui_intr  FOREIGN KEY (interest_id)
                            REFERENCES "Interest"(interest_id)
                            ON DELETE CASCADE
);
