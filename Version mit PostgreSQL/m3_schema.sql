/* -----------------------------------------------------------
   Soziales Netzwerk für Studierende
   Physischer Entwurf – CREATE‑Skript  (Meilenstein 3)
   ----------------------------------------------------------- */

BEGIN;

/* ---------- 1. DOMAINS (ENUM‑ähnliche Prüfdomainen) ---------- */

CREATE DOMAIN visibility_enum        AS VARCHAR(10)
       CHECK (VALUE IN ('public','friends','group'));

CREATE DOMAIN friendship_status_enum AS VARCHAR(8)
       CHECK (VALUE IN ('pending','accepted'));

CREATE DOMAIN participation_status_enum AS VARCHAR(8)
       CHECK (VALUE IN ('going','maybe','not going'));

/* ---------- 2. BASISTABELLEN ---------- */

-- Benutzer*innen
CREATE TABLE "User" (
    user_id        INTEGER GENERATED ALWAYS AS IDENTITY,
    name           VARCHAR(100)      NOT NULL,
    username       VARCHAR(50)       NOT NULL,
    email          VARCHAR(100)      NOT NULL,
    study_program  VARCHAR(100)      NOT NULL,
    semester       SMALLINT          NOT NULL CHECK (semester > 0),
    created_at     TIMESTAMP         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    photo          VARCHAR(255),
    PRIMARY KEY (user_id),
    UNIQUE (username),
    UNIQUE (email)
);

/* --- Interessen (neu in M3) ---------------------------------- */
CREATE TABLE Interest (
    interest_id INTEGER GENERATED ALWAYS AS IDENTITY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    PRIMARY KEY (interest_id)
);

CREATE TABLE UserInterest (
    user_id     INTEGER NOT NULL,
    interest_id INTEGER NOT NULL,
    PRIMARY KEY (user_id, interest_id),
    FOREIGN KEY (user_id)     REFERENCES "User"(user_id)     ON DELETE CASCADE,
    FOREIGN KEY (interest_id) REFERENCES Interest(interest_id) ON DELETE CASCADE
);

-- Gruppen
CREATE TABLE "Group" (
    group_id     INTEGER GENERATED ALWAYS AS IDENTITY,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    name         VARCHAR(100) NOT NULL,
    description  VARCHAR(500),
    PRIMARY KEY (group_id),
    UNIQUE (name)
);

-- Veranstaltungen
CREATE TABLE Event (
    event_id          INTEGER GENERATED ALWAYS AS IDENTITY,
    title             VARCHAR(100)  NOT NULL,
    location          VARCHAR(255)  NOT NULL,
    starts_at         TIMESTAMP     NOT NULL,
    created_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    short_description VARCHAR(500),
    PRIMARY KEY (event_id)
);

/* ---------- 3. POST‑SUPERTYP UND SUBTYPEN ---------- */

CREATE TABLE Post (
    post_id     INTEGER GENERATED ALWAYS AS IDENTITY,
    author_id   INTEGER      NOT NULL,
    group_id    INTEGER,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    visibility  visibility_enum NOT NULL,
    PRIMARY KEY (post_id),
    FOREIGN KEY (author_id) REFERENCES "User"(user_id)  ON DELETE CASCADE,
    FOREIGN KEY (group_id)  REFERENCES "Group"(group_id) ON DELETE SET NULL,
    /* Wenn Sichtbarkeit = 'group', dann MUSS group_id gesetzt sein */
    CHECK ( (visibility = 'group') = (group_id IS NOT NULL) )
);

-- TextPost
CREATE TABLE TextPost (
    post_id  INTEGER PRIMARY KEY,
    content  TEXT     NOT NULL,
    FOREIGN KEY (post_id) REFERENCES Post(post_id) ON DELETE CASCADE
);

-- MediaPost
CREATE TABLE MediaPost (
    post_id  INTEGER PRIMARY KEY,
    media    VARCHAR(255) NOT NULL,
    caption  VARCHAR(255),
    FOREIGN KEY (post_id) REFERENCES Post(post_id) ON DELETE CASCADE
);

-- PollPost
CREATE TABLE PollPost (
    post_id   INTEGER PRIMARY KEY,
    question  VARCHAR(255) NOT NULL,
    FOREIGN KEY (post_id) REFERENCES Post(post_id) ON DELETE CASCADE
);

/* ---------- 4. PollOption (1:n zu PollPost) ---------- */
CREATE TABLE PollOption (
    post_id     INTEGER  NOT NULL,
    option_id   INTEGER  NOT NULL,
    text        VARCHAR(255) NOT NULL,
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (post_id, option_id),
    FOREIGN KEY (post_id) REFERENCES PollPost(post_id) ON DELETE CASCADE
);

/* ---------- 5. Kommentar ---------- */
CREATE TABLE Comment (
    comment_id  INTEGER GENERATED ALWAYS AS IDENTITY,
    post_id     INTEGER NOT NULL,
    author_id   INTEGER NOT NULL,
    content     TEXT    NOT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (comment_id),
    FOREIGN KEY (post_id)   REFERENCES Post(post_id)   ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES "User"(user_id) ON DELETE CASCADE
);

/* ---------- 6. N:M‑Beziehungen ---------- */

-- Like
CREATE TABLE "Like" (
    user_id   INTEGER NOT NULL,
    post_id   INTEGER NOT NULL,
    liked_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES "User"(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES Post(post_id)   ON DELETE CASCADE
);

-- GroupMembership
CREATE TABLE GroupMembership (
    user_id    INTEGER NOT NULL,
    group_id   INTEGER NOT NULL,
    joined_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, group_id),
    FOREIGN KEY (user_id)  REFERENCES "User"(user_id)  ON DELETE CASCADE,
    FOREIGN KEY (group_id) REFERENCES "Group"(group_id) ON DELETE CASCADE
);

-- Participate
CREATE TABLE Participate (
    user_id   INTEGER NOT NULL,
    event_id  INTEGER NOT NULL,
    status    participation_status_enum NOT NULL,
    PRIMARY KEY (user_id, event_id),
    FOREIGN KEY (user_id)  REFERENCES "User"(user_id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES Event(event_id) ON DELETE CASCADE
);

-- Vote
CREATE TABLE Vote (
    user_id   INTEGER NOT NULL,
    post_id   INTEGER NOT NULL,
    option_id INTEGER NOT NULL,
    PRIMARY KEY (user_id, post_id, option_id),
    FOREIGN KEY (user_id)                REFERENCES "User"(user_id)          ON DELETE CASCADE,
    FOREIGN KEY (post_id, option_id)     REFERENCES PollOption(post_id, option_id) ON DELETE CASCADE,
    UNIQUE (user_id, post_id)   -- genau eine Stimme pro Umfrage
);

/* ---------- 7. Ternäre Beziehung create ---------- */
/* Surrogat‑Schlüssel vermeidet NULL im PK */
CREATE TABLE CreateAction (
    create_id INTEGER GENERATED ALWAYS AS IDENTITY,
    user_id   INTEGER NOT NULL,
    group_id  INTEGER NOT NULL,
    event_id  INTEGER,               -- NULL = Gruppe wurde angelegt
    PRIMARY KEY (create_id),
    FOREIGN KEY (user_id)  REFERENCES "User"(user_id)  ON DELETE CASCADE,
    FOREIGN KEY (group_id) REFERENCES "Group"(group_id) ON DELETE CASCADE,
    FOREIGN KEY (event_id) REFERENCES Event(event_id)   ON DELETE CASCADE
);

-- Friendship (rekursiv)
CREATE TABLE Friendship (
    user_id1  INTEGER NOT NULL,
    user_id2  INTEGER NOT NULL,
    status    friendship_status_enum NOT NULL,
    CHECK (user_id1 < user_id2),
    PRIMARY KEY (user_id1, user_id2),
    FOREIGN KEY (user_id1) REFERENCES "User"(user_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id2) REFERENCES "User"(user_id) ON DELETE CASCADE
);

COMMIT;
