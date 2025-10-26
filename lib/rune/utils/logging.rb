# frozen_string_literal: true

# A module responsible for setting up logging functions.
module Rune::Logger::Logging

  def logger
    Logging.logger[self.class.name.split("::").last]
  end

  # Write debug text to the logger
  # @param lines [Array, String] the lines to write to the log.
  def debug(*lines)
    logger.debug lines.join("\n")
  end

  # Write information to the log.
  # @param lines [Array, String] the lines to write to the log.
  def log(*lines)
    logger.info lines.join("\n")
  end

  alias info log

  # Write a warning to the log.
  # @param lines [Array, String] the lines to write to the log.
  def log!(*lines)
    logger.warn lines.join("\n")
  end

  alias warn log!

  # Write an error to the log.
  # @param lines [Array, String] the lines to write to the log.
  def err(*lines)
    logger.error lines.join("\n")
  end

  alias error err

  # Write a fatal error to the log.
  # @param lines [Array, String] the lines to write to the log.
  def err!(*lines)
    logger.fatal lines.join("\n")
  end

  alias fatal err!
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

