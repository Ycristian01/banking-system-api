include CookiesHelper

class TransactionsController < ApplicationController
  before_action :authenticate_user!

  def refresh
    account = current_user.accounts.find_by(account_number: refresh_params[:account_number])

    if account
      begin
        cookies = @current_user.bank_cookies

        if cookies.blank?
          response = BankLoginService.new(@current_user).login
          cookies = get_cookies(response)
        end

        data = TransactionsScrapperService.new(account, cookies, refresh_params[:page]).fetch

        render json: data, status: :ok
      rescue StandardError, HTTParty::Error => e
        render json: { error: e.message }, status: :unprocessable_entity
      end
    else
      render json: { error: "Account not found" }, status: :not_found
    end
  end

  def index
    account = current_user.accounts.find_by(account_number: params[:account_number])

    if account
      start_date = Date.parse(index_params[:start_date]) if index_params[:start_date].present?
      end_date = Date.parse(index_params[:end_date]) + 1 if index_params[:end_date].present?

      transactions = account.transactions.where(date: start_date..end_date).order(date: :desc)

      if transactions.any?
        render json: TransactionSerializer.new(transactions).serializable_hash[:data].map { |acc| acc[:attributes] }, status: :ok
      else
        render json: { error: "Transactions not found" }, status: :not_found
      end
    else
      render json: { error: "Account not found" }, status: :not_found
    end
  end


  private

  def refresh_params
    params.permit(:account_number, :page)
  end

  def index_params
    params.permit(:account_number, :start_date, :end_date)
  end
end
