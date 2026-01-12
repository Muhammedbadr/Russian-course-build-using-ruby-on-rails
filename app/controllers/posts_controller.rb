class PostsController < ApplicationController
  before_action :set_post, only: %i[show edit update destroy]
  before_action :authenticate_user!, except: %i[index show]
  before_action :ensure_admin_user, only: %i[new create edit update destroy]

  # GET /posts
  def index
    @posts = Post.all
    @categories = Category.all

    # 🔍 Search
    if params[:query].present?
      search = "%#{params[:query]}%"
      @posts = @posts.where(
        "title ILIKE ? OR description ILIKE ?",
        search,
        search
      )
    end

    # 🗂 Filter by category
    if params[:category_id].present?
      @posts = @posts
                 .joins(:categories)
                 .where(categories: { id: params[:category_id] })
                 .distinct
    end

    respond_to do |format|
      format.html
      format.turbo_stream do
        render partial: "posts/posts_list",
               locals: { posts: @posts }
      end
    end
  end

  # GET /posts/:id
  def show
  end

  # GET /posts/new
  def new
    @post = Post.new
  end

  # GET /posts/:id/edit
  def edit
  end

  # POST /posts
  def create
    @post = Post.new(post_params)

    if @post.save
      redirect_to @post, notice: "Post was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /posts/:id
  def update
    if @post.update(post_params)
      redirect_to @post,
                  notice: "Post was successfully updated.",
                  status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /posts/:id
  def destroy
    @post.destroy
    redirect_to posts_path,
                notice: "Post was successfully destroyed.",
                status: :see_other
  end

  private

  def set_post
    @post = Post.friendly.find(params[:id])
  end

  def ensure_admin_user
    unless current_user&.email == Rails.application.credentials.dig(:admin, :email)
      redirect_to root_path,
                  alert: "You must be an admin to perform this action"
    end
  end

  def post_params
    params.require(:post).permit(
      :title,
      :description,
      :thumbnail,
      :video_url,
      :pro,
      category_ids: []
    )
  end
end
