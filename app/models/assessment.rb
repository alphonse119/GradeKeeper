class Assessment < ApplicationRecord
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :title, presence: true
  validates :title, length: { maximum: 30 }
  validates :title, uniqueness: { scope: :course_id }

  validates :weight, presence: true
  validates :weight, numericality: {
    greater_than_or_equal_to: 0,
    less_than_or_equal_to: 1
  }

  validate :total_weight_limit

  def total_weight_limit
    if course && weight
      total = course.assessments.where.not(id: id).sum(:weight)

      if (total + weight).round(6) > 1
        errors.add(:weight, "Total assessment weight cannot exceed 100%")
      end
    end
  end
end