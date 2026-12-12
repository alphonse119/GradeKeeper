class GradesController < ApplicationController
  before_action :require_instructor
  before_action :set_enrollment
  before_action :set_grade, only: [:edit, :update, :destroy]

  def index
    @grades = @enrollment.grades
    @assessments = @course.assessments
    @grade = Grade.new
  end

  def create
    @grade = @enrollment.grades.new(grade_params)

    if @grade.save
      redirect_to course_enrollment_grades_path(@course, @enrollment),
                  notice: "Grade successfully added."
    else
      @grades = Grade.where(enrollment_id: @enrollment.id)
      @assessments = @course.assessments
      render :index, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @grade.update(grade_params)
      redirect_to course_enrollment_grades_path(@course, @enrollment),
                  notice: "Grade successfully updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @grade.destroy!

    redirect_to course_enrollment_grades_path(@course, @enrollment),
                notice: "Grade successfully deleted.",
                status: :see_other
  end

  private

  def set_grade
    @grade = @enrollment.grades.find(params[:id])
  end

  def set_enrollment
    @course = Course.find(params[:course_id])
    @enrollment = @course.enrollments.find(params[:enrollment_id])
  end

  def grade_params
    params.require(:grade).permit(:assessment_id, :grade)
  end
end
