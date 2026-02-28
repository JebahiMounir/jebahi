module Sketchup
  class Model
    def get_attribute(dict, key, default = nil)
      default
    end
    def set_attribute(dict, key, value)
      value
    end
    def definitions
      @definitions ||= DefinitionList.new
    end
    def entities
      @entities ||= Entities.new
    end
    def materials
      @materials ||= []
    end
    def start_operation(name, flag)
    end
    def commit_operation
    end
    def save(path)
    end
    def selection
      @selection ||= Selection.new
    end
  end

  class DefinitionList < Array
    def load(path)
      Definition.new
    end
    def [](name)
      nil
    end
  end

  class Definition
    def bounds
      Bounds.new
    end
  end

  class Entities < Array
    def add_group
      Group.new
    end
    def add_instance(definition, transformation)
      Instance.new
    end
    def add_face(*args)
      Face.new
    end
    def clear!
    end
    def grep(klass)
      []
    end
  end

  class Group
    def entities
      @entities ||= Entities.new
    end
    def get_attribute(dict, key, default = nil)
      default
    end
    def set_attribute(dict, key, value)
      value
    end
    def bounds
      Bounds.new
    end
    def transformation
      Transformation.new
    end
    def name=(val)
    end
    def name
      ""
    end
    def erase!
    end
    def valid?
      true
    end
    def hidden=(val)
    end
    def hidden
      false
    end
    def local_bounds
        Bounds.new
    end
  end

  class Instance
    def transform!(tr)
    end
    def name=(val)
    end
    def definition
        Definition.new
    end
  end

  class Face
    def material=(val)
    end
    def back_material=(val)
    end
    def reverse!
    end
    def normal
        Vector3d.new
    end
    def pushpull(val)
    end
  end

  class Selection < Array
    def add_observer(obs)
    end
    def clear
    end
    def add(item)
    end
    def empty?
      true
    end
  end

  class SelectionObserver
  end

  class EntitiesObserver
  end

  class Bounds
    def min
      Point3d.new
    end
    def max
      Point3d.new
    end
    def width
      0
    end
    def height
      0
    end
    def depth
      0
    end
  end

  class Transformation
    def self.new(*args)
      super()
    end
    def *(other)
      Transformation.new
    end
    def self.translation(pos)
      Transformation.new
    end
    def self.scaling(*args)
        Transformation.new
    end
    def self.rotation(*args)
        Transformation.new
    end
  end

  class Color
    def initialize(*args)
    end
  end

  def self.active_model
    @model ||= Model.new
  end

  def self.set_status_text(text, type)
  end

  def self.status_text=(text)
  end
end

module UI
  def self.messagebox(text, type = 0)
    puts "UI.messagebox: #{text}"
  end
  def self.inputbox(*args)
    nil
  end
  def self.savepanel(*args)
    nil
  end
  class Toolbar
    def initialize(name)
    end
    def add_item(cmd)
    end
    def add_separator
    end
    def show
    end
    def hide
    end
  end
  class Command
    def initialize(name, &block)
    end
    def tooltip=(val)
    end
    def small_icon=(val)
    end
    def large_icon=(val)
    end
  end
end

module Geom
  class Point3d
    def initialize(x=0, y=0, z=0)
    end
    def +(other)
      Point3d.new
    end
  end
  class Vector3d
    def initialize(x=0, y=0, z=0)
    end
    def x; 0; end
    def y; 0; end
    def z; 0; end
  end
  class Transformation
    def self.translation(pos)
      Sketchup::Transformation.new
    end
    def self.scaling(*args)
        Sketchup::Transformation.new
    end
    def self.rotation(*args)
        Sketchup::Transformation.new
    end
  end
end

class Numeric
  def mm
    self
  end
end

class String
  def mm
    self.to_f
  end
  def to_l
    self.to_f
  end
end

IDENTITY = Sketchup::Transformation.new
Z_AXIS = Geom::Vector3d.new(0, 0, 1)
ORIGIN = Geom::Point3d.new(0, 0, 0)
SB_PROMPT = 0
MB_OK = 0
MB_ICONINFORMATION = 0

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.shared_context_metadata_behavior = :apply_to_host_groups
end
