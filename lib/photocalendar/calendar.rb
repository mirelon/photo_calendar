# encoding: UTF-8
require 'date'
require 'prawn'

require 'photocalendar/namesdays'

module PhotoCalendar
  # Renders a year-view A3 photo calendar PDF.
  #
  # Photos live in `photos_dir` as `MM-DD-Name.jpg` (or .png); `background.jpg`
  # in the same directory is used as the page background.
  class Calendar
    RED = "cc0000"
    BLACK = "000000"

    attr_reader :photos_dir, :year, :single_photo, :full_height_grid

    def initialize(photos_dir:, year:, single_photo: true, full_height_grid: true)
      @photos_dir = photos_dir
      @year = year
      @single_photo = single_photo
      @full_height_grid = full_height_grid
    end

    def render
      pdf = Prawn::Document.new page_size: "A3", page_layout: :portrait,
                                background: File.join(photos_dir, "background.jpg")
      pdf.font unicode_font_path

      page_width = pdf.bounds.width
      page_height = pdf.bounds.height
      cell_width = page_width / 7
      cell_height = full_height_grid ? 170 : 100
      cell_header_height = 20

      people_by_date = load_people
      start_date = Date.new(year)
      (start_date..Date.new(year, 12, 31)).each do |date|
        if date.day == 1
          top_grid_y = (sundays_in_month(date).size + 1) * cell_height
          month_label = "#{MONTH_NAMES[date.month].upcase}    " if full_height_grid
          month_label_y = full_height_grid ? (page_height + top_grid_y + 70) / 2 : top_grid_y + 70
          pdf.fill_color RED
          pdf.text_box "#{month_label} #{year}",
            at: [0, month_label_y], width: 7 * cell_width,
            align: full_height_grid ? :center : :left, size: 36
          (0..6).each do |weekday|
            pdf.fill_color weekday == 6 ? RED : BLACK
            pdf.text_box DAY_NAMES[weekday + 1],
              at: [weekday * cell_width, top_grid_y + 20],
              width: cell_width, align: :center
          end
        end

        x1 = (date.wday + 6) % 7 * cell_width
        y1 = (sundays_in_month(date).select { |i| i >= date.day }.size + 1) * cell_height
        pdf.fill_color BLACK
        pdf.rectangle [x1, y1], cell_width, cell_height
        pdf.stroke
        pdf.rectangle [x1, y1], cell_width, cell_header_height
        pdf.stroke
        pdf.fill_color "ddddff"
        pdf.fill_rectangle [x1 + 1, y1 - 1], 17, cell_header_height - 2
        pdf.fill_color date.sunday? || holiday?(date) ? RED : BLACK
        pdf.font "Helvetica" do
          pdf.text_box date.day.to_s,
            at: [x1 + 1, y1 - 4], height: cell_header_height - 4, width: 17,
            align: :center, valign: :center, size: 12, style: :bold
        end
        pdf.text_box NAMESDAYS[date.month][date.day].to_s,
          at: [x1 + 15, y1 - 4], width: cell_width - 15,
          height: cell_header_height - 4, valign: :center, align: :center, size: 9

        draw_people pdf, people_by_date["#{date.month}-#{date.day}"],
                    x1: x1, y1: y1, cell_width: cell_width, cell_height: cell_height,
                    cell_header_height: cell_header_height

        pdf.start_new_page if date.next_day.day == 1 && date.next_day.month != 1
      end
      pdf
    end

    private

    def holiday?(date)
      NAMESDAYS[date.month][date.day].to_s.start_with?("Sviatok", "Deň", "Výročie", "Vianoce", "Nový rok")
    end

    def sundays_in_month(date)
      month_end = Date.new(date.year, date.month, -1)
      (date..month_end).select(&:sunday?)
    end

    # Prawn 2.x no longer bundles DejaVu fonts; look for a system TTF with
    # Slovak diacritics coverage instead.
    UNICODE_FONT_CANDIDATES = [
      "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
      "/usr/share/fonts/TTF/DejaVuSans.ttf",
      "/usr/share/fonts/dejavu/DejaVuSans.ttf",
      "/Library/Fonts/Arial Unicode.ttf",
      "/System/Library/Fonts/Supplemental/Arial Unicode.ttf",
      "C:/Windows/Fonts/arial.ttf",
      "C:/Windows/Fonts/segoeui.ttf",
    ].freeze

    def unicode_font_path
      found = UNICODE_FONT_CANDIDATES.find { |path| File.exist?(path) }
      return found if found
      glob = Dir.glob("/usr/share/fonts/**/*{DejaVu,FreeSans,Liberation,Noto}*.ttf").first
      return glob if glob
      abort "Error: no Unicode font found for Slovak namesdays; install DejaVu Sans (fonts-dejavu-core)."
    end

    def load_people
      people = Hash.new { |h, k| h[k] = [] }
      Dir.glob(File.join(photos_dir, "*")).each do |filename|
        next unless %w[.jpg .png].include? File.extname(filename).downcase
        parts = File.basename(filename, ".*").split("-")
        next if parts.size < 2
        month = parts[0].to_i
        day = parts[1].to_i
        next unless Date.valid_date?(year, month, day)
        people["#{month}-#{day}"] << { name: parts[2..-1].join("-"), photo: filename }
      end
      people
    end

    def draw_people(pdf, people, geometry)
      return if people.nil? || people.empty?
      x1, y1 = geometry[:x1], geometry[:y1]
      cell_width, cell_height = geometry[:cell_width], geometry[:cell_height]
      header_h = geometry[:cell_header_height]

      names = people.map { |p| p[:name] }
      pdf.bounding_box([x1, y1 - header_h - 1], width: cell_width, height: cell_height - header_h - 2) do
        pdf.image people.first[:photo], fit: [cell_width - 2, cell_height - header_h - 2], position: :center
      end

      pdf.fill_color "dddddd"
      pdf.transparent(0.5) do
        pdf.fill_rectangle [x1, y1 - cell_height + 15], cell_width, 15
      end
      pdf.fill_color "ffffff"
      pdf.text_box names[0],
        at: [x1 + 2, y1 - cell_height + 15], width: cell_width - 4,
        height: 15, align: :center, valign: :center, size: 10
      return if names.size == 1

      pdf.bounding_box([x1 + 1, y1 - header_h - 1], width: cell_width - 1, height: cell_height - header_h - 1) do
        people.drop(1).each do |person|
          pdf.image person[:photo], position: :right, fit: [cell_width, cell_height - header_h - 2]
        end
      end

      pdf.fill_color "dddddd"
      pdf.transparent(0.5) do
        pdf.fill_rectangle [x1, y1 - cell_height + 15], cell_width, 15
      end
      pdf.fill_color "ffffff"
      if names.size >= 2
        pdf.text_box names[1],
          at: [x1 + 2, y1 - cell_height + 15], width: cell_width - 4,
          height: 15, align: :right, valign: :center, size: 10
      end
      pdf.fill_color BLACK
    end
  end
end
