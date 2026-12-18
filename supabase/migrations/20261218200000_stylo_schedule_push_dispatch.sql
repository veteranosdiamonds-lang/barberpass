create extension if not exists pg_cron;
create extension if not exists pg_net;

select vault.create_secret(
  encode(gen_random_bytes(32), 'hex'),
  'stylo_push_dispatch_secret'
)
where not exists (
  select 1 from vault.decrypted_secrets where name = 'stylo_push_dispatch_secret'
);

select vault.create_secret(
  'https://wfffkfnrlvxlwhbfvwrr.supabase.co',
  'stylo_supabase_url'
)
where not exists (
  select 1 from vault.decrypted_secrets where name = 'stylo_supabase_url'
);

select vault.create_secret(
  'sb_publishable_6h_fXHAJBk5FiB03x5470w_QpehiZl7',
  'stylo_supabase_publishable_key'
)
where not exists (
  select 1 from vault.decrypted_secrets where name = 'stylo_supabase_publishable_key'
);

do $$
begin
  if not exists (
    select 1 from cron.job where jobname = 'stylo-push-dispatch-every-minute'
  ) then
    perform cron.schedule(
      'stylo-push-dispatch-every-minute',
      '* * * * *',
      $job$
        select net.http_post(
          url := (
            select decrypted_secret
            from vault.decrypted_secrets
            where name = 'stylo_supabase_url'
          ) || '/functions/v1/stylo-push-dispatch',
          headers := jsonb_build_object(
            'Content-Type', 'application/json',
            'apikey', (
              select decrypted_secret
              from vault.decrypted_secrets
              where name = 'stylo_supabase_publishable_key'
            ),
            'x-stylo-dispatch-secret', (
              select decrypted_secret
              from vault.decrypted_secrets
              where name = 'stylo_push_dispatch_secret'
            )
          ),
          body := '{}'::jsonb
        );
      $job$
    );
  end if;
end;
$$;
