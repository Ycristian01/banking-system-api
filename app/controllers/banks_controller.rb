class BanksController < ApplicationController
  before_action :authenticate_user!
  
  def accounts
    data = BankScrapperService.new.bank_login

    render json: data, status: data ? :ok : :unprocessable_entity
  end
end