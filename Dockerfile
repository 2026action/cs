FROM eceasy/cli-proxy-api:latest

# No additional setup needed — the base image handles everything.
# Environment variables are configured via Back4app dashboard:
#   PGSTORE_DSN       = PostgreSQL connection string (e.g. Supabase Session Pooler)
#   MANAGEMENT_PASSWORD = Admin panel password