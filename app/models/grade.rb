class Grade < ApplicationRecord
  belongs_to :enrollment
  belongs_to :assessment

  validates :grade, presence: true

  validates :grade, numericality: {
    only_integer: true,
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 120
  }

  validates :assessment_id, uniqueness: {
    scope: :enrollment_id
  }

  validate :same_course

  def same_course
    if enrollment && assessment
      if enrollment.course_id != assessment.course_id
        errors.add(:assessment, "Must belong to the same course")
      end
    end
  end
end