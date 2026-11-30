class EnrollmentsController < ApplicationController
  before_action :require_instructor
  before_action :set_course

  def index
    @enrollments = @course.enrollments
    @students = User.where(role: "student")
  end

  def create
    student = User.where(role: "student").find_by(id: params[:user_id])

    if student
      enrollment = @course.enrollments.new(user: student)

      if enrollment.save
        redirect_to course_enrollments_path(@course),
                    notice: "Student successfully enrolled."
      else
        redirect_to course_enrollments_path(@course),
                    alert: enrollment.errors.full_messages.join(", ")
      end
    else
      redirect_to course_enrollments_path(@course),
                  alert: "Please select a valid student."
    end
  end

  def destroy
    enrollment = @course.enrollments.find(params[:id])
    enrollment.destroy!

    redirect_to course_enrollments_path(@course),
                notice: "Student removed from course.",
                status: :see_other
  end

  private

  def set_course
    @course = Course.find(params[:course_id])
  end
end