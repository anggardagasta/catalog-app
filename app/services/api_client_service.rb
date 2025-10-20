class ApiClientService
  include HTTParty
  
  def initialize
    @base_uri = ENV.fetch('API_BASE_URL', 'http://localhost:3000') # Use environment variable with fallback
    @options = {
      headers: {
        'Content-Type' => 'application/json',
        'Accept' => 'application/json',
        'X-Internal-Secret' => Rails.application.secret_key_base[0..31] # Use first 32 chars as internal secret
      },
      timeout: 5 # Add timeout to prevent hanging requests
    }
  end
  
  # Categories API calls
  def get_categories(params = {})
    begin
      response = HTTParty.get("#{@base_uri}/api/v1/categories", @options.merge(query: params))
      handle_response(response)
    rescue => e
      { success: false, error: "Connection failed: #{e.message}" }
    end
  end
  
  def get_category(id)
    response = HTTParty.get("#{@base_uri}/api/v1/categories/#{id}", @options)
    handle_response(response)
  end
  
  def create_category(category_params)
    response = HTTParty.post("#{@base_uri}/api/v1/categories", @options.merge(body: { category: category_params }.to_json))
    handle_response(response)
  end
  
  def update_category(id, category_params)
    response = HTTParty.put("#{@base_uri}/api/v1/categories/#{id}", @options.merge(body: { category: category_params }.to_json))
    handle_response(response)
  end
  
  def delete_category(id)
    response = HTTParty.delete("#{@base_uri}/api/v1/categories/#{id}", @options)
    handle_response(response)
  end
  
  # Products API calls
  def get_products(params = {})
    begin
      response = HTTParty.get("#{@base_uri}/api/v1/products", @options.merge(query: params))
      handle_response(response)
    rescue => e
      { success: false, error: "Connection failed: #{e.message}" }
    end
  end
  
  def get_product(id)
    response = HTTParty.get("#{@base_uri}/api/v1/products/#{id}", @options)
    handle_response(response)
  end
  
  def create_product(product_params)
    response = HTTParty.post("#{@base_uri}/api/v1/products", @options.merge(body: { product: product_params }.to_json))
    handle_response(response)
  end
  
  def update_product(id, product_params)
    response = HTTParty.put("#{@base_uri}/api/v1/products/#{id}", @options.merge(body: { product: product_params }.to_json))
    handle_response(response)
  end
  
  def delete_product(id)
    response = HTTParty.delete("#{@base_uri}/api/v1/products/#{id}", @options)
    handle_response(response)
  end
  
  private

  def handle_response(response)
    return { success: false, error: 'No response received' } if response.nil?
    
    case response.code
    when 200, 201
      JSON.parse(response.body)
    when 204
      { success: true }
    when 400, 422
      error_data = JSON.parse(response.body) rescue { error: 'Bad Request' }
      { success: false, errors: error_data }
    when 401
      { success: false, error: 'Unauthorized' }
    when 404
      { success: false, error: 'Not Found' }
    when 500
      { success: false, error: 'Internal Server Error' }
    else
      { success: false, error: "HTTP #{response.code}" }
    end
  rescue JSON::ParserError
    { success: false, error: 'Invalid JSON response' }
  rescue => e
    { success: false, error: e.message }
  end
end