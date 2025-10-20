class Dashboard::SessionsController < ApplicationController
  layout 'auth'
  
  def new
    redirect_to dashboard_products_path if logged_in?
  end

  def create
    user = User.find_by(username: login_params[:username]) || 
           User.find_by(email: login_params[:username])

    if user&.authenticate(login_params[:password])
      session[:user_id] = user.id
      redirect_to dashboard_products_path, notice: 'Login successful!'
    else
      flash.now[:alert] = 'Invalid username/email or password'
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session[:user_id] = nil
    redirect_to login_path, notice: 'Logged out successfully!'
  end

  private

  def login_params
    params.permit(:username, :password)
  end
end