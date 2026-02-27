-- Differenz M2 → M3

ALTER TABLE "User" DROP COLUMN IF EXISTS interests;

CREATE TABLE Interest (
  interest_id  INTEGER GENERATED ALWAYS AS IDENTITY,
  name         VARCHAR(100) NOT NULL,
  PRIMARY KEY (interest_id),
  UNIQUE (name)
);

CREATE TABLE UserInterest (
  user_id     INTEGER NOT NULL,
  interest_id INTEGER NOT NULL,
  PRIMARY KEY (user_id, interest_id),
  FOREIGN KEY (user_id)     REFERENCES "User"(user_id)     ON DELETE CASCADE,
  FOREIGN KEY (interest_id) REFERENCES Interest(interest_id) ON DELETE CASCADE
);
