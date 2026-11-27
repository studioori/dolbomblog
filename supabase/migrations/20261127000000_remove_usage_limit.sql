-- 월간 사용 횟수 제한 제거
-- 승인된(is_active) 계정은 횟수와 상관없이 글을 생성할 수 있다.
-- current_usage는 통계용으로 계속 센다 (매월 reset_monthly_usage로 초기화).
-- monthly_limit 컬럼은 구버전 클라이언트 호환을 위해 남겨두되 더 이상 쓰지 않는다.

CREATE OR REPLACE FUNCTION public.can_generate(_user_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT is_active
  FROM public.profiles WHERE id = _user_id
$$;

CREATE OR REPLACE FUNCTION public.increment_usage(_user_id UUID)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  _is_active BOOLEAN;
BEGIN
  SELECT is_active INTO _is_active
  FROM public.profiles WHERE id = _user_id;

  IF NOT COALESCE(_is_active, FALSE) THEN
    RETURN FALSE;
  END IF;

  UPDATE public.profiles
  SET current_usage = current_usage + 1, updated_at = now()
  WHERE id = _user_id;

  RETURN TRUE;
END;
$$;
