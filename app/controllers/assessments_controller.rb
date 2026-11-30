class AssessmentsController < ApplicationController
  before_action :require_instructor
  before_action :set_course

  def index
    @assessments = @course.assessments
    @assessment = Assessment.new
  end

  def create
    @assessment = @course.assessments.new(assessment_params)

    if @assessment.save
      redirect_to course_assessments_path(@course),
                  notice: "Assessment successfully created."
    else
      @assessments = @course.assessments.reload
      render :index, status: :unprocessable_content
    end
  end

  def destroy
    assessment = @course.assessments.find(params[:id])
    assessment.destroy!

    redirect_to course_assessments_path(@course),
                notice: "Assessment successfully deleted.",
                status: :see_other
  end

def edit
  @assessment = @course.assessments.find(params[:id])
end

def update
  @assessment = @course.assessments.find(params[:id])

  if @assessment.update(assessment_params)
    redirect_to course_assessments_path(@course),
                notice: "Assessment successfully updated."
  else
    render :edit, status: :unprocessable_content
  end
end

  private

  def set_course
    @course = Course.find(params[:course_id])
  end

  def assessment_params
    params.require(:assessment).permit(:title, :weight)
  end
end