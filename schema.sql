CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 telegram_id BIGINT UNIQUE NOT NULL,
 username TEXT,
 first_name TEXT NOT NULL,
 last_name TEXT,
 date_of_birth DATE,
 age_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
 latitude DOUBLE PRECISION,
 longitude DOUBLE PRECISION,
 location_updated_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 last_active_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 status TEXT NOT NULL DEFAULT 'active' CHECK(status IN ('active','suspended','deleted'))
);

CREATE TABLE profiles (
 user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 display_name TEXT NOT NULL,
 bio TEXT NOT NULL DEFAULT '',
 interests TEXT[] NOT NULL DEFAULT '{}',
 verified BOOLEAN NOT NULL DEFAULT FALSE,
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE preferences (
 user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 min_age INT NOT NULL DEFAULT 18,
 max_age INT NOT NULL DEFAULT 99,
 max_distance_km INT NOT NULL DEFAULT 25,
 online_only BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE profile_photos (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 file_url TEXT NOT NULL,
 sort_order INT NOT NULL DEFAULT 0,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE likes (
 from_user UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 to_user UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(from_user,to_user),
 CHECK(from_user<>to_user)
);

CREATE TABLE passes (
 from_user UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 to_user UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(from_user,to_user),
 CHECK(from_user<>to_user)
);

CREATE TABLE matches (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 user_a UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 user_b UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 UNIQUE(user_a,user_b),
 CHECK(user_a<user_b)
);

CREATE TABLE conversations (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 match_id UUID UNIQUE NOT NULL REFERENCES matches(id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE messages (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
 sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 body TEXT NOT NULL CHECK(length(body) BETWEEN 1 AND 4000),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE blocks (
 blocker_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 blocked_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(blocker_id,blocked_id),
 CHECK(blocker_id<>blocked_id)
);

CREATE TABLE reports (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 reporter_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 reported_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 reason TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'open' CHECK(status IN ('open','reviewing','resolved','dismissed')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX users_location_idx ON users(latitude,longitude);
CREATE INDEX users_active_idx ON users(last_active_at);
CREATE INDEX messages_conversation_idx ON messages(conversation_id,created_at);
