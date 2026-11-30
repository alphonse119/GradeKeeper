class StudentsController < ApplicationController
  before_action :require_instructor
  before_action :set_student, only: [:show, :edit, :update, :destroy]

  def index
    @students = User.where(role: "student")

    respond_to do |format|
      format.html
      format.json do
        render json: @students.as_json(
          only: [:id, :name, :surname, :email]
        )
      end
    end
  end

  def show
    respond_to do |format|
      format.html
      format.json do
        render json: @student.as_json(
          only: [:id, :name, :surname, :email]
        )
      end
    end
  end

  def new
    @student = User.new
  end

  def create
    @student = User.new(student_params)
    @student.role = "student"

    respond_to do |format|
      if @student.save
        format.html do
          redirect_to students_path, notice: "Student successfully created."
        end

        format.json do
          render json: @student.as_json(
            only: [:id, :name, :surname, :email]
          ), status: :created
        end
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @student.errors, status: :unprocessable_content }
      end
    end
  end

  def edit
  end

  def update
    respond_to do |format|
      if @student.update(student_params)
        format.html do
          redirect_to students_path, notice: "Student successfully updated."
        end

        format.json do
          render json: @student.as_json(
            only: [:id, :name, :surname, :email]
          )
        end
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @student.errors, status: :unprocessable_content }
      end
    end
  end

  def destroy
    @student.destroy!

    respond_to do |format|
      format.html do
        redirect_to students_path,
                    notice: "Student successfully deleted.",
                    status: :see_other
      end

      format.json { head :no_content }
    end
  end

  private

  def set_student
    @student = User.where(role: "student").find(params[:id])
  end

  def student_params
    params.require(:user).permit(:name, :surname, :email, :password)
  end
end