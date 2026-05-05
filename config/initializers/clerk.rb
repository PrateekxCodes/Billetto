Clerk.configure do |config|
  config.secret_key = ENV.fetch("CLERK_SECRET_KEY", "sk_test_dummy")
  config.publishable_key = ENV.fetch("CLERK_PUBLISHABLE_KEY", "pk_test_ZHVtbXkuY2xlcmsuYWNjb3VudHMuZGV2JA==")
end
