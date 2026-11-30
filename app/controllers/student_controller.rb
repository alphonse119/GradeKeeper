class StudentController < ApplicationController
  before_action :require_student

  def index
    @enrollments = current_user.enrollments
  end

  def grades
    @enrollment = current_user.enrollments.find(params[:id])
    @course = @enrollment.course
    @grades = @enrollment.grades
  end
end