Rails.application.config.to_prepare do
  Statesman.configure do
    storage_adapter(StatesmanBoundParametersAdapter)
  end
end
