# frozen_string_literal: true

class AccountsController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = current_user
    @memorials = current_user.memorials
  end

  def settings
    @user = current_user
  end

  def update
    @user = current_user
    
    if params[:user][:password].present?
      if @user.update_with_password(user_params_with_password)
        bypass_sign_in(@user)
        redirect_to account_path, notice: "Password updated successfully."
      else
        render :settings, status: :unprocessable_entity
      end
    else
      if @user.update(user_params)
        redirect_to account_path, notice: "Account updated successfully."
      else
        render :settings, status: :unprocessable_entity
      end
    end
  end

  def destroy_account
    @user = current_user
    
    if params[:confirm_email] == @user.email
      @user.destroy
      redirect_to root_path, notice: "Your account has been deleted."
    else
      redirect_to account_settings_path, alert: "Email confirmation did not match."
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :avatar_url, :notification_email)
  end

  def user_params_with_password
    params.require(:user).permit(:current_password, :password, :password_confirmation)
  end
end
