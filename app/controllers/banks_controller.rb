class BanksController < ApplicationController
  before_action :authenticate_user!

  def accounts
    data = BankScrapperService.new(current_user).fetch_bank_data

    render json: data, status: data ? :ok : :unprocessable_entity
  end
end
