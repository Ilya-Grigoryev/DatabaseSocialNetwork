# Student Social Network — Database Systems Course Project

Relational model of a **student social network** (users, groups, posts, events, likes, comments, polls).  
**Goal:** showcase DB skills — schema, **triggers**, **stored procedures**, constraints, analytical SQL, index tuning.  
**Stack:** Oracle 19c & PostgreSQL · SQL/PL-SQL · Python (Jupyter, Faker).

---

## Schema (main entities)

```mermaid
erDiagram
    User ||--o{ Post : "authors"
    User }o--o{ User : "Friendship"
    User }o--o{ Group : "GroupMembership"
    User }o--o{ Event : "Participate"
    User ||--o{ Like : ""
    User }o--o{ Interest : "UserInterest"
    Group ||--o{ Post : "group posts"
    Post ||--o| TextPost : "1:1"
    Post ||--o| MediaPost : "1:1"
    Post ||--o| PollPost : "1:1"
    PollPost ||--o{ PollOption : ""
    Post ||--o{ Comment : ""
    Post ||--o{ Like : ""
    User ||--o{ Vote : "poll"
    PollOption ||--o{ Vote : ""
    User ||--o{ CreateAction : ""
    Group ||--o{ CreateAction : ""
    Event ||--o{ CreateAction : ""
    Event }o--o{ User : "Participate"
    Interest ||--o{ UserInterest : ""
    User {
        int user_id PK
        string username UK
        string email UK
    }
    Post {
        int post_id PK
        int author_id FK
        enum visibility
        int like_count
    }
    Group { int group_id PK }
    Event { int event_id PK }
    Comment { int comment_id PK }
```

---

## What runs in the database

```mermaid
flowchart TB
    T["Triggers: comment_id seq, like_count"]
    P["Procedures: participation, delete posts"]
    A["Analytics: top groups, influencer, NOT EXISTS"]
    I["Tuning: EXPLAIN, index author_id+created_at"]
    T --> A
    P --> I
```

| Triggers | Procedures | Constraints |
|----------|------------|-------------|
| **TRG_COMMENT_BI** — BEFORE INSERT on `Comment`, sets `comment_id` from sequence | **sp_update_participation** — update status in `Participate` | CHECK (visibility, status), UNIQUE (vote once per poll), FK CASCADE/SET NULL |
| **TRG_LIKE_AIUD** — AFTER INSERT/DELETE on `Like`, updates `Post.like_count` | **sp_delete_posts_by_user** — deletes from `Like` first, then `Post` (trigger-safe) | Supertype/subtype: `Post` → TextPost, MediaPost, PollPost |

---

## Repository layout

```mermaid
flowchart TB
    M2[M2 Schema + demo data + drop]
    M3[M3 Triggers + procedures + analytics + index tuning]
    PG["Version mit PostgreSQL"]
    M2 --> M3
    M3 --> PG
    M2 --> S2["Sources/M2/sql/"]
    M3 --> S3["Sources/M3/sql/"]
    PG --> PGF["Version mit PostgreSQL/"]
```

| Folder | Contents |
|--------|----------|
| **Sources/M2/** | `aufgabe2-3.ipynb`, `sql/` — schema (Oracle + PG), sample data, drop |
| **Sources/M3/** | `aufgabe3-3.ipynb`, `sql/` — full schema, triggers, procedures, M2→M3 patch |
| **Version mit PostgreSQL/** | M3 variant for PostgreSQL (schema, triggers, procedures) |

---

## Run

- **Oracle:** set `ORACLE_USER`, `ORACLE_PW`, `ORACLE_DSN` in the notebook → run cells in order.
- **PostgreSQL:** `docker run --name ssw-pg -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=ssw -p 5432:5432 -d postgres:15` (or use notebook in M2).
- **Order:** schema → triggers → procedures → data gen & analytics. SQL files in `Sources/M2/sql/` and `Sources/M3/sql/` can be run manually.

**Python:** `oracledb`, `psycopg2`, `Faker`, Jupyter.
