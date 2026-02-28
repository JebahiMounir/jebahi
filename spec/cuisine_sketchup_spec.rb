require 'spec_helper'
require_relative '../cuisine_sketchup'

RSpec.describe CuisineBuilder do
  describe '.convert_for_sketchup' do
    it 'converts a symbol to a string' do
      expect(CuisineBuilder.convert_for_sketchup(:test)).to eq('test')
    end

    it 'converts hash keys and values recursively' do
      input = { a: :b, c: { d: :e } }
      expected = { 'a' => 'b', 'c' => { 'd' => 'e' } }
      expect(CuisineBuilder.convert_for_sketchup(input)).to eq(expected)
    end

    it 'converts array elements recursively' do
      input = [:a, { b: :c }]
      expected = ['a', { 'b' => 'c' }]
      expect(CuisineBuilder.convert_for_sketchup(input)).to eq(expected)
    end

    it 'leaves other types unchanged' do
      expect(CuisineBuilder.convert_for_sketchup(123)).to eq(123)
      expect(CuisineBuilder.convert_for_sketchup("hello")).to eq("hello")
      expect(CuisineBuilder.convert_for_sketchup(true)).to eq(true)
    end
  end

  describe '.rot_ilot' do
    let(:model) { Sketchup.active_model }

    it 'returns the default angle when no attribute is set' do
      allow(model).to receive(:get_attribute).with("CUISINE", "angle_ilot", 180).and_return(180)
      expect(CuisineBuilder.rot_ilot).to eq(180)
    end

    it 'returns the stored angle as an integer' do
      allow(model).to receive(:get_attribute).with("CUISINE", "angle_ilot", 180).and_return("90")
      expect(CuisineBuilder.rot_ilot).to eq(90)
    end
  end

  describe 'module variables' do
    it 'allows setting and getting piece_data' do
      data = { largeur: 4000 }
      CuisineBuilder.piece_data = data
      expect(CuisineBuilder.piece_data).to eq(data)
    end

    it 'allows setting and getting cuisine_style' do
      CuisineBuilder.cuisine_style = :rustique
      expect(CuisineBuilder.cuisine_style).to eq(:rustique)
    end

    it 'allows setting and getting cuisine_poignee' do
      CuisineBuilder.cuisine_poignee = :gola
      expect(CuisineBuilder.cuisine_poignee).to eq(:gola)
    end
  end
end
