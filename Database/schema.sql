CREATE TABLE public.test_table (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL
);

ALTER TABLE public.test_table ENABLE ROW LEVEL SECURITY;
