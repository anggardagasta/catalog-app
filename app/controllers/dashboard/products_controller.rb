require 'ostruct'

class Dashboard::ProductsController < ApplicationController
  layout 'dashboard'
  before_action :require_login
  before_action :set_product, only: [:show, :edit, :update, :destroy]

  def index
    # Build query parameters for API call
    api_params = {}
    api_params[:publish] = params[:publish] if params[:publish].present?
    api_params[:category_id] = params[:category_id] if params[:category_id].present?
    api_params[:search] = params[:search] if params[:search].present?
    api_params[:page] = params[:page] if params[:page].present?
    api_params[:per_page] = params[:per_page] if params[:per_page].present?
    
    # Get products from API
    api_response = api_client.get_products(api_params)
    
    # Debug logging
    Rails.logger.info "API Response: #{api_response.inspect}"
    
    if api_response && api_response['success'] != false && api_response['data']
      @products = api_response['data']['products'] || []
    else
      @products = []
      error_message = api_response ? (api_response['error'] || api_response['message']) : 'Failed to connect to API'
      flash.now[:alert] = "Error loading products: #{error_message}"
    end
    
    # Get categories from API for filter dropdown
    categories_response = api_client.get_categories(publish: 'true')
    if categories_response && categories_response['success'] != false && categories_response['data']
      @categories = categories_response['data']['categories'] || []
    else
      @categories = []
    end
  end

  def show
    # Product data is already loaded in set_product
  end

  def new
    @product = OpenStruct.new
    @product.errors = ActiveModel::Errors.new(@product)
    
    # Add form compatibility methods to OpenStruct
    def @product.persisted?
      false # This is a new product, not yet persisted
    end
    
    def @product.to_param
      nil # New record doesn't have an ID yet
    end
    
    def @product.model_name
      ActiveModel::Name.new(self.class, nil, "Product")
    end
    
    # Get categories from API
    categories_response = api_client.get_categories(publish: 'true')
    if categories_response && categories_response['success'] != false && categories_response['data']
      @categories = categories_response['data']['categories'] || []
    else
      @categories = []
      flash.now[:alert] = "Error loading categories"
    end
  end

  def create
    # Create product via API
    api_response = api_client.create_product(product_params)
    
    if api_response && api_response['success'] != false && api_response['data']
      redirect_to dashboard_product_path(api_response['data']['product']['id']), 
                  notice: 'Product was successfully created.'
    else
      @product = OpenStruct.new(product_params)
      
      # Add errors method to OpenStruct if it doesn't exist
      def @product.errors
        @errors ||= ActiveModel::Errors.new(self)
      end
      
      # Add persisted? method to OpenStruct for form_with compatibility
      def @product.persisted?
        false # This is a new product, not yet persisted
      end
      
      # Get categories for form
      categories_response = api_client.get_categories(publish: 'true')
      @categories = categories_response && categories_response['success'] != false && categories_response['data'] ? 
                   (categories_response['data']['categories'] || []) : []
      
      # Handle validation errors
      if api_response && api_response['errors']
        api_response['errors'].each do |field, messages|
          messages.each { |msg| @product.errors.add(field, msg) } if @product.respond_to?(:errors)
        end
      end
      
      flash.now[:alert] = api_response ? (api_response['error'] || 'Failed to create product') : 'Failed to connect to API'
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # Only proceed if @product was successfully set by set_product
    return unless @product
    
    # Convert hash to OpenStruct for form binding
    @product = OpenStruct.new(@product || {})
    @product.errors = ActiveModel::Errors.new(@product)
    
    # Add form compatibility methods to OpenStruct
    def @product.persisted?
      true # This is an existing product being edited
    end
    
    def @product.to_param
      self.id.to_s
    end
    
    def @product.model_name
      ActiveModel::Name.new(self.class, nil, "Product")
    end
    
    # Get categories from API
    categories_response = api_client.get_categories(publish: 'true')
    if categories_response && categories_response['success'] != false && categories_response['data']
      @categories = categories_response['data']['categories'] || []
    else
      @categories = []
      flash.now[:alert] = "Error loading categories"
    end
  end

  def update
    # Update product via API
    api_response = api_client.update_product(@product['id'], product_params)
    
    if api_response && api_response['success'] != false
      redirect_to dashboard_product_path(@product['id']), 
                  notice: 'Product was successfully updated.'
    else
      # Get categories for form
      categories_response = api_client.get_categories(publish: 'true')
      @categories = categories_response && categories_response['success'] != false ? 
                   (categories_response['data']['categories'] || []) : []
      
      flash.now[:alert] = api_response ? (api_response['error'] || 'Failed to update product') : 'Failed to connect to API'
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Delete product via API
    api_response = api_client.delete_product(params[:id])
    
    if api_response && api_response['success'] != false
      redirect_to dashboard_products_path,
                  notice: 'Product was successfully deleted.'
    else
      error_message = api_response ? (api_response['error'] || 'Failed to delete product') : 'Failed to connect to API'
      redirect_to dashboard_products_path,
                  alert: error_message
    end
  end

  private

  def set_product
    api_response = api_client.get_product(params[:id])
    
    if api_response && api_response['success'] != false && api_response['data']
      @product = api_response['data']['product']
      # Ensure @product is a hash and remove any nil keys
      if @product.is_a?(Hash)
        @product = @product.compact
      end
    else
      redirect_to dashboard_products_path, alert: 'Product not found'
      return
    end
  end

  def product_params
    params.require(:product).permit(:name, :category_id, :publish)
  end
  
  def api_client
    @api_client ||= ApiClientService.new
  end
end