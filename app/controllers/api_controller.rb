class ApiController < ApplicationController

  def transcript
    if current_user.nil?
      render json: { error: "Login required" }, status: :unauthorized
      return
    end

    student = User.find_by(id: params[:student_id], role: "student")

    if student.nil?
      render json: { error: "Student not found" }, status: :not_found
      return
    end

    if current_user.role != "instructor" && current_user.id != student.id
      render json: { error: "Access denied" }, status: :forbidden
      return
    end

    enrollments = student.enrollments
    transcript = {}

    enrollments.each do |enrollment|
      course = enrollment.course
      semester = course.semester
        if params[:start_semester].present?
    if semester_order(semester) < semester_order(params[:start_semester])
      next
    end
  end

  if params[:end_semester].present?
    if semester_order(semester) > semester_order(params[:end_semester])
      next
    end
  end

      if transcript[semester].nil?
        transcript[semester] = []
      end

      transcript[semester] << {
        code: course.code,
        name: course.name,
        overall_grade: enrollment.overall_grade
      }
    end

    render json: {
      student_id: student.id,
      name: student.name,
      surname: student.surname,
      courses: transcript
    }
  end

  def submit_grade
  if current_user.nil?
    render json: { error: "Login required" }, status: :unauthorized
    return
  end

  if current_user.role != "instructor"
    render json: { error: "Access denied" }, status: :forbidden
    return
  end

  results = []

  if !params[:grades].is_a?(Array)
    render json: { error: "Grades must be a list" }, status: :bad_request
    return
  end

  params[:grades].each do |entry|
    student = User.find_by(id: entry[:student_id], role: "student")

    course = Course.find_by(
      code: entry[:course_code],
      semester: entry[:semester]
    )

    if student.nil? || course.nil?
      results << { error: "Student or course not found" }
      next
    end

    enrollment = Enrollment.find_by(user: student, course: course)

    assessment = course.assessments.find_by(
      title: entry[:assessment_title]
    )

    if enrollment.nil? || assessment.nil?
      results << { error: "Enrollment or assessment not found" }
      next
    end

    grade = Grade.find_or_initialize_by(
      enrollment: enrollment,
      assessment: assessment
    )

    grade.grade = entry[:grade]

    if grade.save
      results << {
        student_id: student.id,
        assessment: assessment.title,
        grade: grade.grade,
        status: "Saved"
      }
    else
      results << { errors: grade.errors.full_messages }
    end
  end

  render json: { results: results }
end

private

def semester_order(semester)
  parts = semester.split(" ")

  year = parts[1].to_i

  if parts[0] == "Spring"
    return year * 2
  else
    return year * 2 + 1
  end
end

end
