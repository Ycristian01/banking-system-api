class AccountsController < ApplicationController
  before_action :authenticate_user!

  def refresh
    data = AccountsScrapperService.new(current_user).fetch

    render json: data, status: data ? :ok : :unprocessable_entity
  end

  def index
    accounts = current_user.accounts

    if accounts
      render json: AccountShowSerializer.new(accounts).serializable_hash[:data].map { |acc| acc[:attributes] }, status: :ok
    else
      render json: { error: "Accounts not found" }, status: :not_found
    end
  end

  def show
    account = current_user.accounts.find_by(account_number: params[:account_number])

    if account
      render json: AccountShowSerializer.new(account).serializable_hash[:data][:attributes], status: :ok
    else
      render json: { error: "Account not found" }, status: :not_found
    end
  end
end
