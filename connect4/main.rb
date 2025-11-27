class Board
    def initialize
        @grid = Array.new(6) { Array.new(7, '_') }
        @current_token = '0'
    end

    def print_board
        puts('Current Board:')
        @grid.each { |row| puts row.join(' ') }
        puts('--------------')
    end

    def place_token(column, token)
        empty_row = resolve_last_empty_row(column)
        @grid[empty_row][column-1] = @current_token
        return empty_row, column - 1
    end

    def winner_move?(row, column, token)
        return true if horizontal_winning_move?(row, column, token)
        return true if vertical_winning_move?(row, column, token)
        return true if diving_diagonal_winning_move?(row, column, token)
        return true if rising_diagonal_winning_move?(row, column, token)
        false
    end

    def horizontal_winning_move?(row, col, token)
        start_col_index = [col - 3, 0].max
        end_col_index = [col + 3, @grid.first.length - 1].min
        elements_to_check = (start_col_index..end_col_index).map { |col_index| @grid[row][col_index] }
        four_consecutive_token?(elements_to_check, token)
    end

    def vertical_winning_move?(row, col, token)
        return false if row + 3 >= @grid.length

        (1..3).all? { |i| @grid[row + i][col] == token }
    end

    def four_consecutive_token?(elements_to_check, token)
        elements_to_check.each_cons(4).any? { |group| group.all? { |v| v == token } }
    end

    def diving_diagonal_winning_move?(row, col, token)
        available_rows = @grid.length
        available_cols = @grid.first.length
        diving_diagonal = (-3..3).map { |offset|
            current_row = row + offset
            current_col = col + offset
            current_row.between?(0, available_rows - 1) && current_col.between?(0, available_cols - 1) ? @grid[current_row][current_col] : nil
        }.compact
        four_consecutive_token?(diving_diagonal, token)
    end

    def rising_diagonal_winning_move?(row, col, token)
        available_rows = @grid.length
        available_cols = @grid.first.length
        diving_diagonal = (-3..3).map { |offset|
            current_row = row + offset
            current_col = col - offset
            current_row.between?(0, available_rows - 1) && current_col.between?(0, available_cols - 1) ? @grid[current_row][current_col] : nil
        }.compact
        four_consecutive_token?(diving_diagonal, token)
    end

    def swap_tokens
        @current_token = @current_token == '0' ? 'X' : '0'
    end

    def play_game(moves)
        moves.each do |move|
            row, column = place_token(move, @current_token)
            break if winner_move?(row, column, @current_token)
            swap_tokens
        end

        puts "Game Over! Winner is #{@current_token}"
        print_board
    end

    def resolve_last_empty_row(column)
        current_column = column - 1
        raise ArgumentError, "Invalid column #{column}" if current_column < 0 || current_column >= @grid.first.length

        (@grid.length - 1).downto(0) do |current_index|
            return current_index if @grid[current_index][current_column] == '_'
        end

        raise StandardError, "Column #{column} is full"
    end
end

# init
arg = ARGV[0]
moves = arg.split(',').map{|s| Integer(s.strip)}
b = Board.new
b.play_game(moves)
