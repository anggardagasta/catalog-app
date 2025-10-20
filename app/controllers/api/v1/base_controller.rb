class Api::V1::BaseController < ApplicationController
  protect_from_forgery with: :null_session
  before_action :authenticate_user!

  private

  def authenticate_user!
    # Check for internal secret first (for dashboard API calls)
    internal_secret = request.headers['X-Internal-Secret']
    if internal_secret.present? && internal_secret == Rails.application.secret_key_base[0..31]
      # For internal calls, use the first user as the authenticated user
      @current_user = User.first
      return
    end
    
    # Otherwise, use JWT token authentication
    token = request.headers['Authorization']&.split(' ')&.last
    
    if token.blank?
      render json: { error: 'Authorization token required' }, status: :unauthorized
      return
    end

    begin
      decoded_token = JWT.decode(token, Rails.application.secret_key_base, true, { algorithm: 'HS256' })
      payload = decoded_token[0]
      
      # Verify it's an access token
      unless payload['type'] == 'access'
        render json: { error: 'Invalid token type. Access token required' }, status: :unauthorized
        return
      end
      
      user_id = payload['user_id']
      @current_user = User.find(user_id)
    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
      render json: { error: 'Invalid or expired token' }, status: :unauthorized
    end
  end

  def current_user
    @current_user
  end

  def render_success(data = {}, message = 'Success', status = :ok)
    render json: {
      success: true,
      message: message,
      data: data
    }, status: status
  end

  def render_error(message = 'Error', status = :bad_request, errors = nil)
    response = {
      success: false,
      message: message
    }
    response[:errors] = errors if errors.present?
    
    render json: response, status: status
  end
end