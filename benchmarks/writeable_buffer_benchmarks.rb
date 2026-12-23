require_relative 'benchmark_helper'

class WriteableBenchmarks

  attr_reader :table

  def initialize

    puts "Benchmarking write operations with a sample size of #{SAMPLE_COUNT}...\nStarting in 4 seconds..."
    sleep(4)
    puts 'Starting...'

    @table = Terminal::Table.new do |tbl|
      tbl.title = "Writeable Packet Benchmarks"
      tbl.headings = [
        'Operation',
        'User CPU Time',
        'System CPU Time',
        'Total CPU time',
        'Elapsed real time'
      ]
    end
  end

  def benchmark_write_byte
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_byte') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFF..0xFF), type: :byte)
      end
    end

    
    @table.add_row(["write_byte",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def self.run
    instance = WriteableBenchmarks.new
    instance.benchmark_write_byte
    instance.benchmark_write_special_byte
    instance.benchmark_write_short
    instance.benchmark_write_special_short
    instance.benchmark_write_int24
    instance.benchmark_write_special_int24
    instance.benchmark_write_smart
    instance.benchmark_write_special_smart
    instance.benchmark_write_int
    instance.benchmark_write_special_int
    instance.benchmark_write_long
    instance.benchmark_write_special_long
    instance.benchmark_write_string
    puts instance.table
  end

  def benchmark_write_special_byte
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_special_byte') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFF..0xFF),
                      type: :byte,
                      signed: %i[true false].sample,
                      mutation: %i[STD ADD NEG SUB].sample)
      end
    end

    @table.add_row(["write_special_byte",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_short
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_short') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFFFF / 2..0xFFFF / 2), type: :short)
      end
    end

    @table.add_row(["write_short",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_special_short
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_special_short') do
      SAMPLE_COUNT.times do
        @buffer.write(rand((-0xFFFF / 2)..(0xFFFF / 2)),
                      type: :short,
                      signed: %i[true false].sample,
                      mutation: %i[STD ADD NEG SUB].sample,
                      order: %i[BIG LITTLE].sample)
      end
    end

    @table.add_row(["write_special_short",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_int24
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_int24') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFFFF..0xFFFF), type: :int24)
      end
    end

    @table.add_row(["write_int24",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_special_int24
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_special_int24') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFFFF..0xFFFF),
                      type: :int24,
                      signed: %i[true false].sample,
                      mutation: %i[STD ADD NEG SUB].sample,
                      order: %i[BIG MIDDLE LITTLE].sample)
      end
    end

    @table.add_row(["write_special_int24",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_int
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_int') do
      SAMPLE_COUNT.times do
        @buffer.write(rand((-0xFFFFFFFF / 2)..(0xFFFFFFFF / 2)), type: :int)
      end
    end

    @table.add_row(["write_int",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_special_int
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_special_int') do
      SAMPLE_COUNT.times do
        @buffer.write(rand((-0xFFFFFFFF / 2)..(0xFFFFFFFF / 2)),
                      type: :int,
                      signed: %i[true false].sample,
                      mutation: %i[STD ADD NEG SUB].sample,
                      order: %i[BIG MIDDLE INVERSE_MIDDLE LITTLE].sample)
      end
    end

    @table.add_row(["write_special_int",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_smart
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_smart') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFF..(0xFFFF / 2)), type: :smart)
      end
    end

    @table.add_row(["write_smart",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_special_smart
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_special_smart') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFF..(0xFFFF / 2)),
                      type: :smart,
                      signed: %i[true false].sample,
                      mutation: %i[STD ADD NEG SUB].sample)
      end
    end

    @table.add_row(["write_special_smart",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_long
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_long') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFFFFFFFF...0xFFFFFFFF), type: :long)
      end
    end

    @table.add_row(["write_long",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_special_long
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_special_long') do
      SAMPLE_COUNT.times do
        @buffer.write(rand(-0xFFFFFFFF...0xFFFFFFFF),
                      type: :long,
                      signed: %i[true false].sample,
                      mutation: %i[STD ADD NEG SUB].sample,
                      order: %i[BIG LITTLE].sample)
      end
    end

    @table.add_row(["write_special_long",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_write_string
    payload = "The quick brown fox jumps over the lazy dog"
    @buffer = Rune::Network::Buffer.new(mode: 'w')
    result = Benchmark.measure('write_string') do
      SAMPLE_COUNT.times do
        @buffer.write(payload, type: :string)
      end
    end

    @table.add_row(["write_string",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end
end

############################################################################################################
#  Copyright (c) 2023, Patrick W.                                                                          #
#  All rights reserved.                                                                                    #
#                                                                                                          #
#  Redistribution and use in source and binary forms, with or without                                      #
#  modification, are permitted provided that the following conditions are met:                             #
#                                                                                                          #
#  * Redistributions of source code must retain the above copyright notice, this                           #
#    list of conditions and the following disclaimer.                                                      #
#                                                                                                          #
#  * Redistributions in binary form must reproduce the above copyright notice,                             #
#    this list of conditions and the following disclaimer in the documentation                             #
#    and/or other materials provided with the distribution.                                                #
#                                                                                                          #
#  * Neither the name of the copyright holder nor the names of its                                         #
#    contributors may be used to endorse or promote products derived from                                  #
#    this software without specific prior written permission.                                              #
#                                                                                                          #
#  THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"                             #
#  AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE                               #
#  IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE                          #
#  DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE                            #
#  FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL                              #
#  DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR                              #
#  SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER                              #
#  CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,                           #
#  OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE                           #
#  OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.                                    #
#                                                                                                          #
############################################################################################################
