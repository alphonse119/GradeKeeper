# Instructors

User.find_or_create_by!(email: "instructor@example.com") do |user|
  user.name = "John"
  user.surname = "Millers"
  user.password = "Teacher123"
  user.role = "instructor"
end

User.find_or_create_by!(email: "sarah@example.com") do |user|
  user.name = "Sarah"
  user.surname = "Johnson"
  user.password = "Teacher456"
  user.role = "instructor"
end

# Students

students = [
  ["Michael", "Brown", "student@example.com"],
  ["David", "Wilson", "david@example.com"],
  ["James", "Smith", "james@example.com"],
  ["Emma", "Taylor", "emma@example.com"],
  ["Robert", "Jones", "robert@example.com"],
  ["Olivia", "White", "olivia@example.com"],
  ["Daniel", "Clark", "daniel@example.com"],
  ["Sophia", "Lewis", "sophia@example.com"],
  ["William", "Walker", "william@example.com"],
  ["Emily", "Hall", "emily@example.com"]
]

students.each do |name, surname, email|
  User.find_or_create_by!(email: email) do |user|
    user.name = name
    user.surname = surname
    user.password = "Student123"
    user.role = "student"
  end
end

# Courses

courses = [
  ["CS101", "Introduction to Programming", "Fall 2026"],
  ["CS102", "Database Systems", "Fall 2026"],
  ["CS103", "Computer Networks", "Fall 2026"],
  ["CS104", "Web Development", "Fall 2025"],
  ["CS105", "Software Engineering", "Fall 2025"],
  ["CS106", "Operating Systems", "Fall 2025"],
  ["CS107", "Artificial Intelligence", "Fall 2024"],
  ["CS108", "Data Structures", "Fall 2024"],
  ["CS109", "Computer Security", "Fall 2026"],
  ["CS110", "Computer Architecture", "Fall 2025"]
]

courses.each do |code, name, semester|
  Course.find_or_create_by!(code: code) do |course|
    course.name = name
    course.semester = semester
    course.catalog_data = "Introduction to #{name}."
  end
end

# Assessments

Course.where(code: courses.map { |course| course[0] }).each do |course|
  if course.assessments.empty?

    course.assessments.create!(
      title: "Midterm Test",
      weight: 0.25
    )

    course.assessments.create!(
      title: "Project",
      weight: 0.35
    )

    course.assessments.create!(
      title: "Final Exam",
      weight: 0.40
    )

  end
end

# Enrollments and grades

students.each_with_index do |student_data, index|

  student = User.find_by!(email: student_data[2])

  3.times do |number|

    course_data = courses[(index + number) % courses.length]
    course = Course.find_by!(code: course_data[0])

    enrollment = Enrollment.find_or_create_by!(
      user: student,
      course: course
    )

    course.assessments.each do |assessment|

      Grade.find_or_create_by!(
        enrollment: enrollment,
        assessment: assessment
      ) do |grade|
        grade.grade = rand(50..100)
      end

    end
  end
end

puts "Database seeded successfully!"
puts "Instructors: #{User.where(role: 'instructor').count}"
puts "Students: #{User.where(role: 'student').count}"
puts "Courses: #{Course.count}"
puts "Assessments: #{Assessment.count}"
puts "Enrollments: #{Enrollment.count}"
puts "Grades: #{Grade.count}"