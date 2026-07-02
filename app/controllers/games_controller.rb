require "net/http"
require "json"

class GamesController < ApplicationController
  def new
    @letters = Array.new(10) { ("A".."Z").to_a.sample }
  end

  def score
    @letters = params[:letters].split(" ")
    @word = params[:word].to_s.upcase

    @message =
      if !buildable_from_grid?(@word, @letters)
        "Sorry but #{@word} can't be built out of #{@letters.join(', ')}"
      elsif !valid_english_word?(@word)
        "Sorry, #{@word} is not a valid English word"
      else
        "Congratulations, #{@word} is valid!"
      end
  end

  private

  def buildable_from_grid?(word, letters)
    available = letters.dup
    word.chars.all? do |char|
      idx = available.index(char)
      next false unless idx
      available.delete_at(idx)
      true
    end
  end

  def valid_english_word?(word)
    uri = URI("https://dictionary.lewagon.com/#{word.downcase}")
    response = JSON.parse(Net::HTTP.get(uri))
    response["found"]
  end
end
