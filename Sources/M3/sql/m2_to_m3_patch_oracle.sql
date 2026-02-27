/* ============================================================
   m2_to_m3_patch_oracle.sql   –   Differenz M2 → M3 (Oracle)
   ============================================================ */

----------------------------------------------------------------
-- 1.  interests-Spalte aus "User" entfernen
----------------------------------------------------------------
--#DDL
ALTER TABLE "User" DROP COLUMN interests;

----------------------------------------------------------------
-- 2.  Neue Tabellen  Interest  und  UserInterest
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
