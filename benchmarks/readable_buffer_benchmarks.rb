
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

require_relative 'benchmark_helper'

class ReadableBufferBenchmarks

  attr_reader :table

  def initialize
    @payload = JUNK_DATA.call
    puts "Generated payload of #{@payload.bytesize} bytes"
    sleep(5)

    @buffer = Rune::Network::Buffer.new(mode: 'r')
    @buffer << @payload
    @table = Terminal::Table.new do |tbl|
      tbl.title = "Readable Packet Benchmarks"
      tbl.headings = [
        'Operation',
        'User CPU Time',
        'System CPU Time',
        'Total CPU time',
        'Elapsed real time'
      ]
    end

    puts "Benchmarking read operations with a sample size of #{SAMPLE_COUNT}...\nStarting in 4 seconds..."
    sleep(4)
    puts 'Starting...'
  end

  def self.run
    instance = ReadableBufferBenchmarks.new
    instance.benchmark_read_byte
    instance.benchmark_read_special_byte
    instance.benchmark_read_short
    instance.benchmark_read_special_short
    instance.benchmark_read_int24
    instance.benchmark_read_special_int24
    instance.benchmark_read_smart
    instance.benchmark_read_special_smart
    instance.benchmark_read_int
    instance.benchmark_read_special_int
    instance.benchmark_read_long
    instance.benchmark_read_special_long
    puts instance.table
  end

  def benchmark_read_byte
    result = Benchmark.measure('read_byte') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :byte)
      end
    end

    @table.add_row(["read_byte",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_special_byte
    result = Benchmark.measure('read_special_byte') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :byte,
                     signed: %i[true false].sample,
                     mutation: %i[STD ADD NEG SUB].sample)
      end
    end

    @table.add_row(["read_special_byte",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_short
    result = Benchmark.measure('read_short') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :short)
      end
    end

    @table.add_row(["read_short",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_special_short
    result = Benchmark.measure('read_special_short') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :short,
                     signed: %i[true false].sample,
                     mutation: %i[STD ADD NEG SUB].sample,
                     order: %i[BIG LITTLE].sample)
      end
    end

    @table.add_row(["read_special_short",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_int24
    result = Benchmark.measure('read_int24') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :int24)
      end
    end

    @table.add_row(["read_int24",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_special_int24
    result = Benchmark.measure('read_special_int24') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :int24,
                     signed: %i[true false].sample,
                     mutation: %i[STD ADD NEG SUB].sample,
                     order: %i[BIG MIDDLE LITTLE].sample)
      end
    end

    @table.add_row(["read_special_int24",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_int
    result = Benchmark.measure('read_int') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :int)
      end
    end

    @table.add_row(["read_int",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_special_int
    result = Benchmark.measure('read_special_int') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :int,
                     signed: %i[true false].sample,
                     mutation: %i[STD ADD NEG SUB].sample,
                     order: %i[BIG MIDDLE INVERSE_MIDDLE LITTLE].sample)
      end
    end

    @table.add_row(["read_special_int",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_smart
    result = Benchmark.measure('read_smart') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :smart)
      end
    end

    @table.add_row(["read_smart",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_special_smart
    result = Benchmark.measure('read_special_smart') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :smart,
                     signed: %i[true false].sample,
                     mutation: %i[STD ADD NEG SUB].sample,
                     order: %i[BIG LITTLE].sample)
      end
    end

    @table.add_row(["read_special_smart",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_long
    result = Benchmark.measure('read_long') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :long)
      end
    end

    @table.add_row(["read_long",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_special_long
    result = Benchmark.measure('read_special_long') do
      SAMPLE_COUNT.times do
        @buffer.read(type: :long,
                     signed: %i[true false].sample,
                     mutation: %i[STD ADD NEG SUB].sample,
                     order: %i[BIG LITTLE].sample)
      end
    end

    @table.add_row(["read_special_long",
                    result.utime.round(5),
                    result.stime.round(5),
                    result.total.round(5),
                    result.real.round(5)])
  end

  def benchmark_read_string
    Benchmark.bm do |x|
      x.report('read_string') do
        SAMPLE_COUNT.times do
          @buffer.read(type: :string)
        end
      end
    end
  end
end