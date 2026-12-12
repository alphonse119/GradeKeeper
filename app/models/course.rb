class Course < ApplicationRecord
  has_many :enrollments, dependent: :destroy
  has_many :students, through: :enrollments, source: :user
  has_many :assessments, dependent: :destroy

  validates :code, presence: true, uniqueness: true, length: { in: 5..6 }

  validates :name, presence: true, length: { maximum: 50 }

  validates :semester, presence: true, length: { maximum: 10 }

  validates :catalog_data, length: { maximum: 500 }

  def statistics
    results = []

    enrollments.each do |enrollment|
      if enrollment.grades.any?
        results << enrollment.overall_grade
      end
    end

    return nil if results.empty?

    count = results.length

    mean = results.sum.to_f / count

    variance = 0

    results.each do |result|
      variance += (result - mean) ** 2
    end

    deviation = Math.sqrt(variance / count)

    {
      count: count,
      min: results.min,
      max: results.max,
      mean: mean.round(2),
      deviation: deviation.round(2)
    }
  end
end
