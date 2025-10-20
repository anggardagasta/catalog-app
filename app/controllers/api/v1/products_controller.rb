class Api::V1::ProductsController < Api::V1::BaseController
  before_action :set_product, only: [:show, :update, :destroy]

  # GET /api/v1/products
  def index
    @products = Product.includes(:category)
    
    # Apply filters if provided
    @products = @products.where(publish: params[:publish]) if params[:publish].present?
    @products = @products.where(category_id: params[:category_id]) if params[:category_id].present?
    @products = @products.where("name ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    
    # Pagination
    page = params[:page]&.to_i || 1
    per_page = [params[:per_page]&.to_i || 10, 100].min # Max 100 per page
    offset = (page - 1) * per_page
    
    total_count = @products.count
    @products = @products.limit(per_page).offset(offset)
    
    products_data = @products.map do |product|
      {
        id: product.id,
        name: product.name,
        publish: product.publish,
        category: {
          id: product.category.id,
          name: product.category.name
        },
        created_at: product.created_at,
        updated_at: product.updated_at
      }
    end
    
    render_success({
      products: products_data,
      pagination: {
        current_page: page,
        per_page: per_page,
        total_count: total_count,
        total_pages: (total_count.to_f / per_page).ceil
      }
    })
  end

  # GET /api/v1/products/:id
  def show
    product_data = {
      id: @product.id,
      name: @product.name,
      publish: @product.publish,
      category: {
        id: @product.category.id,
        name: @product.category.name
      },
      created_at: @product.created_at,
      updated_at: @product.updated_at
    }
    
    render_success({ product: product_data })
  end

  # POST /api/v1/products
  def create
    @product = Product.new(product_params)

    if @product.save
      product_data = {
        id: @product.id,
        name: @product.name,
        publish: @product.publish,
        category: {
          id: @product.category.id,
          name: @product.category.name
        },
        created_at: @product.created_at,
        updated_at: @product.updated_at
      }
      
      render_success({ product: product_data }, 'Product created successfully', :created)
    else
      render_error('Failed to create product', :unprocessable_entity, @product.errors.full_messages)
    end
  end

  # PATCH/PUT /api/v1/products/:id
  def update
    if @product.update(product_params)
      product_data = {
        id: @product.id,
        name: @product.name,
        publish: @product.publish,
        category: {
          id: @product.category.id,
          name: @product.category.name
        },
        created_at: @product.created_at,
        updated_at: @product.updated_at
      }
      
      render_success({ product: product_data }, 'Product updated successfully')
    else
      render_error('Failed to update product', :unprocessable_entity, @product.errors.full_messages)
    end
  end

  # DELETE /api/v1/products/:id
  def destroy
    if @product.destroy
      render_success({}, 'Product deleted successfully')
    else
      render_error('Failed to delete product', :unprocessable_entity, @product.errors.full_messages)
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Product not found', :not_found)
  end

  def product_params
    params.require(:product).permit(:name, :category_id, :publish)
  end
end