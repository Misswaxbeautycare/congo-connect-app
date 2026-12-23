create or replace function block_offplatform_contact() returns trigger
language plpgsql as $$
declare t text := lower(coalesce(new.content, ''));
begin
  if length(regexp_replace(t, '[^0-9]', '', 'g')) >= 8 then
    raise exception 'hors_plateforme';
  end if;
  if t ~ '((z[eé]ro|un|deux|trois|quatre|cinq|six|sept|huit|neuf)[\s,.-]+){5,}(z[eé]ro|un|deux|trois|quatre|cinq|six|sept|huit|neuf)' then
    raise exception 'hors_plateforme';
  end if;
  if t ~ '[a-z0-9._%+-]+\s?(@|\(at\)|\[at\])\s?[a-z0-9.-]+\.[a-z]{2,}'
     or t ~ '(https?://|www\.|wa\.me|t\.me)'
     or t ~ '(whats\s?app|watsap|wassap|telegram|snapchat|instagram|facebook|messenger|tiktok|viber|wechat)'
     or t ~ '(^|\s)@\w{3,}' then
    raise exception 'hors_plateforme';
  end if;
  return new;
end $$;
