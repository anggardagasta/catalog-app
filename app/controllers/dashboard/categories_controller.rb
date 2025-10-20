require 'ostruct'

class Dashboard::CategoriesController < ApplicationController
  layout 'dashboard'
  before_action :require_login
  before_action :set_category, only: [:show, :edit, :update, :destroy]

  def index
    # Build query parameters for API call
    api_params = {}
    api_params[:publish] = params[:publish] if params[:publish].present?
    api_params[:search] = params[:search] if params[:search].present?
    
    # Get categories from API
    api_response = api_client.get_categories(api_params)
    
    if api_response && api_response['success'] != false && api_response['data']
      @categories = api_response['data']['categories'] || []
    else
      @categories = []
      error_message = api_response ? (api_response['error'] || api_response['message']) : 'Failed to connect to API'
      flash.now[:alert] = "Error loading categories: #{error_message}"
    end
  end

  def show
    # Get products for this category from API
    products_response = api_client.get_products(category_id: @category['id'])
    
    if products_response && products_response['success'] != false && products_response['data']
      all_products = products_response['data']['products'] || []
      @products = all_products.first(10) # Limit to 10 products like the original
    else
      @products = []
      flash.now[:alert] = "Error loading products for this category"
    end
  end

  def new
    @category = OpenStruct.new
    @category.errors = ActiveModel::Errors.new(@category)
    
    # Add form compatibility methods to OpenStruct
    def @category.persisted?
      false # This is a new category, not yet persisted
    end
    
    def @category.to_param
      nil # New record doesn't have an ID yet
    end
    
    def @category.model_name
      ActiveModel::Name.new(self.class, nil, "Category")
    end
  end

  def create
    # Create category via API
    api_response = api_client.create_category(category_params)
    
    if api_response && api_response['success'] != false && api_response['data']
      redirect_to dashboard_category_path(api_response['data']['category']['id']), 
                  notice: 'Category was successfully created.'
    else
      @category = OpenStruct.new(category_params)
      
      # Add errors method to OpenStruct if it doesn't exist
      def @category.errors
        @errors ||= ActiveModel::Errors.new(self)
      end
      
      # Add persisted? method to OpenStruct for form_with compatibility
      def @category.persisted?
        false # This is a new category, not yet persisted
      end
      
      # Handle validation errors
      if api_response && api_response['errors']
        api_response['errors'].each do |field, messages|
          @category.errors.add(field, messages.join(', '))
        end
      end
      
      flash.now[:alert] = api_response ? (api_response['error'] || 'Failed to create category') : 'Failed to connect to API'
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # Only proceed if @category was successfully set by set_category
    return unless @category
    
    # Convert hash to OpenStruct for form binding
    @category = OpenStruct.new(@category || {})
    @category.errors = ActiveModel::Errors.new(@category)
    
    # Add form compatibility methods to OpenStruct
    def @category.persisted?
      true # This is an existing category being edited
    end
    
    def @category.to_param
      self.id.to_s
    end
    
    def @category.model_name
      ActiveModel::Name.new(self.class, nil, "Category")
    end
  end

  def update
    # Update category via API
    api_response = api_client.update_category(params[:id], category_params)
    
    if api_response && api_response['success'] != false
      redirect_to dashboard_category_path(params[:id]),
                  notice: 'Category was successfully updated.'
    else
      flash.now[:alert] = api_response ? (api_response['error'] || 'Failed to update category') : 'Failed to connect to API'
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    # Check if category has products before deletion
    if @category['products_count'] && @category['products_count'] > 0
      redirect_to dashboard_categories_path, alert: 'Cannot delete category with existing products.'
    else
      # Delete category via API
      api_response = api_client.delete_category(params[:id])
    
      if api_response && api_response['success'] != false
        redirect_to dashboard_categories_path,
                    notice: 'Category was successfully deleted.'
      else
        error_message = api_response ? (api_response['error'] || 'Failed to delete category') : 'Failed to connect to API'
        redirect_to dashboard_categories_path,
                    alert: error_message
      end
    end
  end

  private

  def set_category
    api_response = api_client.get_category(params[:id])
    
    if api_response && api_response['success'] != false && api_response['data']
      @category = api_response['data']['category']
      # Ensure @category is a hash and remove any nil keys
      if @category.is_a?(Hash)
        @category = @category.compact
      end
    else
      redirect_to dashboard_categories_path, alert: 'Category not found'
      return
    end
  end

  def category_params
    params.require(:category).permit(:name, :publish)
  end
  
  def api_client
    @api_client ||= ApiClientService.new
  end
end