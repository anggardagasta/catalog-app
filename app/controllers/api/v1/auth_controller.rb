class Api::V1::AuthController < Api::V1::BaseController
  def login
    user = User.find_by(username: login_params[:username]) || 
           User.find_by(email: login_params[:username])

    if user&.authenticate(login_params[:password])
      access_token = generate_jwt_token(user, 'access')
      refresh_token = generate_jwt_token(user, 'refresh')
      
      render_success({
        user: {
          id: user.id,
          username: user.username,
          email: user.email
        },
        access_token: access_token,
        refresh_token: refresh_token,
        token_type: 'Bearer',
        expires_in: 1.hour.to_i
      }, 'Login successful')
    else
      render_error('Invalid username/email or password', :unauthorized)
    end
  end

  def refresh
    token = request.headers['Authorization']&.split(' ')&.last
    
    if token.blank?
      render_error('Refresh token required', :unauthorized)
      return
    end

    begin
      decoded_token = JWT.decode(token, Rails.application.secret_key_base, true, { algorithm: 'HS256' })
      payload = decoded_token[0]
      
      # Verify it's a refresh token
      unless payload['type'] == 'refresh'
        render_error('Invalid token type', :unauthorized)
        return
      end
      
      user = User.find(payload['user_id'])
      access_token = generate_jwt_token(user, 'access')
      refresh_token = generate_jwt_token(user, 'refresh')
      
      render_success({
        access_token: access_token,
        refresh_token: refresh_token,
        token_type: 'Bearer',
        expires_in: 1.hour.to_i
      }, 'Token refreshed successfully')
      
    rescue JWT::DecodeError, ActiveRecord::RecordNotFound
      render_error('Invalid or expired refresh token', :unauthorized)
    end
  end

  def logout
    render_success({}, 'Logout successful')
  end

  private

  def login_params
    params.require(:auth).permit(:username, :password)
  end

  def generate_jwt_token(user, type = 'access')
    case type
    when 'access'
      exp_time = 1.hour.from_now
    when 'refresh'
      exp_time = 7.days.from_now
    end

    payload = {
      user_id: user.id,
      username: user.username,
      type: type,
      exp: exp_time.to_i
    }
    
    JWT.encode(payload, Rails.application.secret_key_base, 'HS256')
  end
end