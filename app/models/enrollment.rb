class Enrollment < ApplicationRecord
  belongs_to :user
  belongs_to :course

  has_many :grades, dependent: :destroy

  validates :user_id, uniqueness: {
    scope: :course_id
  }

  def overall_grade
    total = 0

    grades.each do |grade|
      total = total + grade.grade * grade.assessment.weight
    end

    total.round(2)
  end
end