class Api::V1::CategoriesController < Api::V1::BaseController
  before_action :set_category, only: [:update, :destroy]

  # GET /api/v1/categories
  def index
    # Use a single query with LEFT JOIN to get product counts efficiently
    @categories = Category.left_joins(:products)
                         .select('categories.*, COUNT(products.id) as products_count')
                         .group('categories.id')
    
    # Apply filters if provided
    @categories = @categories.where(publish: params[:publish]) if params[:publish].present?
    @categories = @categories.where("categories.name ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    
    # Order by name
    @categories = @categories.order('categories.name')
    
    categories_data = @categories.map do |category|
      {
        id: category.id,
        name: category.name,
        publish: category.publish,
        products_count: category.products_count.to_i, # Convert to integer since it comes as string from SQL
        created_at: category.created_at,
        updated_at: category.updated_at
      }
    end
    
    render_success({ categories: categories_data })
  end

  # GET /api/v1/categories/:id
  def show
    # Use a single query to get category with product count
    @category = Category.left_joins(:products)
                       .select('categories.*, COUNT(products.id) as products_count')
                       .group('categories.id')
                       .find(params[:id])
    
    category_data = {
      id: @category.id,
      name: @category.name,
      publish: @category.publish,
      products_count: @category.products_count.to_i,
      created_at: @category.created_at,
      updated_at: @category.updated_at
    }
    
    render_success({ category: category_data })
  end

  # POST /api/v1/categories
  def create
    @category = Category.new(category_params)

    if @category.save
      category_data = {
        id: @category.id,
        name: @category.name,
        publish: @category.publish,
        products_count: @category.products_count,
        created_at: @category.created_at,
        updated_at: @category.updated_at
      }
      
      render_success({ category: category_data }, 'Category created successfully', :created)
    else
      render_error('Failed to create category', :unprocessable_entity, @category.errors.full_messages)
    end
  end

  # PATCH/PUT /api/v1/categories/:id
  def update
    if @category.update(category_params)
      category_data = {
        id: @category.id,
        name: @category.name,
        publish: @category.publish,
        products_count: @category.products_count,
        created_at: @category.created_at,
        updated_at: @category.updated_at
      }
      
      render_success({ category: category_data }, 'Category updated successfully')
    else
      render_error('Failed to update category', :unprocessable_entity, @category.errors.full_messages)
    end
  end

  # DELETE /api/v1/categories/:id
  def destroy
    if @category.destroy
      render_success({}, 'Category deleted successfully')
    else
      render_error('Failed to delete category', :unprocessable_entity, @category.errors.full_messages)
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error('Category not found', :not_found)
  end

  def category_params
    params.require(:category).permit(:name, :publish)
  end
end