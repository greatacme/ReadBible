-- users 테이블에 개인 글자 크기 설정 컬럼 추가 (NULL 허용: 미설정 시 기존 localStorage 값/기본값 120% 사용)
BEGIN;

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS font_size smallint;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conrelid = 'public.users'::regclass
      AND conname = 'users_font_size_check'
  ) THEN
    ALTER TABLE public.users
      ADD CONSTRAINT users_font_size_check
      CHECK (font_size IS NULL OR (font_size >= 100 AND font_size <= 240));
  END IF;
END
$$;

COMMIT;

-- 확인: font_size (smallint, YES) 및 users_font_size_check 제약조건 표시
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'users'
  AND column_name = 'font_size';

SELECT conname, pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE conrelid = 'public.users'::regclass
  AND conname = 'users_font_size_check';
