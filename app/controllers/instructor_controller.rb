class InstructorController < ApplicationController
  before_action :require_instructor

  def index
  end

  def edit
    @instructor = current_user
  end

  def update
    @instructor = current_user

    if @instructor.update(instructor_params)
      redirect_to instructor_path, notice: "Personal information updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def instructor_params
    params.require(:user).permit(:name, :surname, :email, :password)
  end
end