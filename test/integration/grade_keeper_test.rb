require "test_helper"

class GradeKeeperTest < ActionDispatch::IntegrationTest
  test "welcome page is public and courses require login" do
    get welcome_path
    assert_response :success
    assert_select "a", text: "View Roster"
    assert_select "a", text: "Statistics"
    get courses_path
    assert_redirected_to login_path
  end

  test "instructor navigation is shared and not duplicated" do
    login_as(users(:one))
    [welcome_path, courses_path, students_path, profile_path].each do |path|
      get path
      assert_response :success
      assert_select "a[href='#{instructor_path}']", count: 1
    end
    get instructor_path
    assert_select "a[href='#{instructor_path}']", count: 0
    assert_select "a[href='#{root_path}']", count: 1
  end

  test "student can view own grades but not manage courses" do
    login_as(users(:two))
    get student_grades_path(enrollments(:one))
    assert_response :success
    assert_select "a[href='#{student_dashboard_path}']", count: 1
    assert_select "h3", text: "Overall Grade: 40.0"
    get courses_path
    assert_redirected_to student_dashboard_path
    get course_enrollments_path(courses(:one))
    assert_redirected_to student_dashboard_path
  end

  test "instructor can access roster assessments and grades" do
    login_as(users(:one))
    course = courses(:one)
    enrollment = enrollments(:one)
    get course_enrollments_path(course)
    assert_response :success
    get course_assessments_path(course)
    assert_response :success
    get edit_course_assessment_path(course, assessments(:one))
    assert_response :success
    get course_enrollment_grades_path(course, enrollment)
    assert_response :success
    get edit_course_enrollment_grade_path(course, enrollment, grades(:one))
    assert_response :success
  end

  test "assessment create update and delete still work" do
    login_as(users(:one))
    course = courses(:one)
    assert_difference("Assessment.count", 1) do
      post course_assessments_path(course), params: { assessment: { title: "Project", weight: 0.25 } }
    end
    assert_redirected_to course_assessments_path(course)
    assessment = course.assessments.find_by!(title: "Project")
    patch course_assessment_path(course, assessment), params: { assessment: { weight: 0.4 } }
    assert_redirected_to course_assessments_path(course)
    assert_equal 0.4, assessment.reload.weight
    assert_difference("Assessment.count", -1) do
      delete course_assessment_path(course, assessment)
    end
    assert_redirected_to course_assessments_path(course)
  end

  test "grade changes and statistics use the weighted grade" do
    login_as(users(:one))
    grade = grades(:one)
    patch course_enrollment_grade_path(courses(:one), enrollments(:one), grade),
      params: { grade: { grade: 100 } }
    assert_redirected_to course_enrollment_grades_path(courses(:one), enrollments(:one))
    assert_equal 100, grade.reload.grade
    assert_equal 50.0, enrollments(:one).overall_grade
    assert_equal 50.0, courses(:one).statistics[:mean]
  end

  test "validation errors still display on the form" do
    login_as(users(:one))
    post courses_path, params: { course: { code: "AB", name: "Test", semester: "Spr 2026" } }
    assert_response :unprocessable_content
    assert_select "ul.text-danger li"
  end

  test "student form remains available for the instructor" do
    login_as(users(:one))
    get new_student_path
    assert_response :success
    assert_select "input[name='user[name]']"
    get edit_student_path(users(:two))
    assert_response :success
    get profile_path
    assert_response :success
    assert_select "input[name='user[email]']"
  end

  test "transcript and grade API preserve data and permissions" do
    student = users(:two)
    get "/api/transcript/#{student.id}"
    assert_response :unauthorized
    login_as(student)
    get "/api/transcript/#{student.id}"
    assert_response :success
    assert_equal 40.0, JSON.parse(response.body)["courses"][courses(:one).semester][0]["overall_grade"]
    get "/api/transcript/#{student.id}", params: { start_semester: courses(:two).semester }
    assert_response :success
    assert_equal [courses(:two).semester], JSON.parse(response.body)["courses"].keys
    post "/api/grades", params: { grades: [] }, as: :json
    assert_response :forbidden
    delete logout_path
    login_as(users(:one))
    post "/api/grades", params: { grades: [{
      student_id: student.id,
      course_code: courses(:one).code,
      semester: courses(:one).semester,
      assessment_title: assessments(:one).title,
      grade: 95
    }] }, as: :json
    assert_response :success
    assert_equal "Saved", JSON.parse(response.body)["results"][0]["status"]
    assert_equal 95, grades(:one).reload.grade
    get students_path(format: :json)
    assert_response :success
    assert_equal ["email", "id", "name", "surname"], JSON.parse(response.body).first.keys.sort
  end

  private

  def login_as(user)
    post login_path, params: { email: user.email, password: "TestPass123" }
  end
end
