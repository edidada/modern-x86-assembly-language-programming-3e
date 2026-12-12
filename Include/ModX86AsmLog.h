//-----------------------------------------------------------------------------
// ModX86AsmLog.h
//
// File logging for the book's example programs.
//
// The examples print their results with std::cout / std::cerr.  This header
// tees those two streams so the exact same text also lands in a log file,
// without touching a single line of the reporting code:
//
//     #include "ModX86AsmLog.h"
//
//     int main()
//     {
//         ModX86AsmLog log("Ch02_01");
//         ...
//
// Console output is unchanged (the original stream buffers stay in place).
//
// Where the log goes:
//   - $MODX86ASM_LOG_DIR (or %MODX86ASM_LOG_DIR%) when set, else
//   - ./Logs relative to the current working directory.
// File name: <example>.log, truncated on every run, so repeated runs replace
// the previous log instead of appending to it.
// Builds that reuse the same sources under a different target name (the GNU as
// variants) get their name from -DMODX86ASM_LOG_TAG="Ch02_01_gas".
//
// Backend: spdlog is used when the build provides it (CMake option
// X86ASM_LOG_WITH_SPDLOG).  The Visual Studio projects and the Linux
// makefiles have no spdlog include path, so there the header falls back to a
// plain std::ofstream tee.  Both backends are portable across Windows, Linux
// and macOS and produce the same transcript.
//-----------------------------------------------------------------------------

#ifndef MODX86ASM_LOG_H
#define MODX86ASM_LOG_H

#include <chrono>
#include <cstddef>
#include <cstdlib>
#include <ctime>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <memory>
#include <mutex>
#include <streambuf>
#include <string>
#include <string_view>

#if defined(__has_include)
#  if __has_include(<spdlog/spdlog.h>)
#    include <spdlog/spdlog.h>
#    include <spdlog/sinks/basic_file_sink.h>
#    define MODX86ASM_LOG_SPDLOG 1
#  endif
#endif

namespace modx86asm {

inline std::string environment_value(const char* name)
{
#if defined(_WIN32)
    char* buffer = nullptr;
    size_t length = 0;
    if (_dupenv_s(&buffer, &length, name) == 0 && buffer != nullptr)
    {
        std::string value(buffer);
        std::free(buffer);
        return value;
    }
    return {};
#else
    const char* value = std::getenv(name);
    return value != nullptr ? std::string(value) : std::string();
#endif
}

inline std::string utc_timestamp()
{
    const std::time_t now = std::time(nullptr);
    std::tm tm{};
#if defined(_WIN32)
    gmtime_s(&tm, &now);
#else
    gmtime_r(&now, &tm);
#endif
    char buffer[32];
    std::strftime(buffer, sizeof buffer, "%Y-%m-%dT%H:%M:%SZ", &tm);
    return buffer;
}

inline std::string platform_tag()
{
#if defined(_WIN32)
    return "windows-x64";
#elif defined(__APPLE__)
    return "macos";
#elif defined(__linux__)
    return "linux-x64";
#else
    return "unknown";
#endif
}

// A sink accepts the raw text that the example wrote to the console.
class Sink
{
public:
    virtual ~Sink() = default;
    virtual void write(std::string_view text) = 0;
    virtual void flush() = 0;
};

// Fallback backend: byte for byte copy into the log file.
class StreamSink final : public Sink
{
public:
    explicit StreamSink(const std::string& path)
        : file_(path, std::ios::binary | std::ios::trunc)
    {
    }

    void write(std::string_view text) override
    {
        if (file_)
            file_.write(text.data(), static_cast<std::streamsize>(text.size()));
    }

    void flush() override
    {
        if (file_)
            file_.flush();
    }

private:
    std::ofstream file_;
};

#if defined(MODX86ASM_LOG_SPDLOG)
// spdlog backend: one record per output line.  The pattern is "%v" so no
// timestamp or level is injected into the transcript; spdlog appends exactly
// one newline per record, which reproduces the original text.
class SpdlogSink final : public Sink
{
public:
    explicit SpdlogSink(const std::string& path)
    {
        auto file_sink = std::make_shared<spdlog::sinks::basic_file_sink_mt>(path, true);
        logger_ = std::make_shared<spdlog::logger>("modx86asm", file_sink);
        logger_->set_pattern("%v");
        logger_->flush_on(spdlog::level::info);
    }

    void write(std::string_view text) override
    {
        size_t start = 0;
        while (start < text.size())
        {
            const size_t newline = text.find('\n', start);
            if (newline == std::string_view::npos)
            {
                pending_.append(text.substr(start));
                return;
            }

            std::string line = pending_;
            line.append(text.substr(start, newline - start));
            pending_.clear();
            logger_->info("{}", line);
            start = newline + 1;
        }
    }

    void flush() override
    {
        if (!pending_.empty())
        {
            logger_->info("{}", pending_);
            pending_.clear();
        }
        logger_->flush();
    }

private:
    std::shared_ptr<spdlog::logger> logger_;
    std::string pending_;
};
#endif

// Stream buffer that forwards every byte to the original console buffer and
// to the log file.  The mutex keeps multi-threaded examples from interleaving
// half lines in the log.
class TeeBuf final : public std::streambuf
{
public:
    TeeBuf(std::streambuf* console, Sink* sink)
        : console_(console), sink_(sink)
    {
    }

    std::streambuf* console_buffer() const { return console_; }

protected:
    int_type overflow(int_type ch) override
    {
        if (traits_type::eq_int_type(ch, traits_type::eof()))
            return traits_type::not_eof(ch);

        const char c = traits_type::to_char_type(ch);
        std::lock_guard<std::mutex> guard(mutex_);
        console_->sputc(c);
        sink_->write(std::string_view(&c, 1));
        return ch;
    }

    std::streamsize xsputn(const char* text, std::streamsize count) override
    {
        std::lock_guard<std::mutex> guard(mutex_);
        console_->sputn(text, count);
        sink_->write(std::string_view(text, static_cast<size_t>(count)));
        return count;
    }

    int sync() override
    {
        std::lock_guard<std::mutex> guard(mutex_);
        sink_->flush();
        return console_->pubsync();
    }

private:
    std::streambuf* console_;
    Sink* sink_;
    std::mutex mutex_;
};

class ModX86AsmLog
{
public:
    explicit ModX86AsmLog(const std::string& example, const std::string& directory = {})
        : started_(std::chrono::steady_clock::now())
    {
        example_ = example;

#ifdef MODX86ASM_LOG_TAG
        // The GNU as target compiles the same sources as the NASM target, so
        // CMake injects the executable name here to keep the two logs apart.
        example_ = MODX86ASM_LOG_TAG;
#endif

        path_ = resolve_path(example_, directory);

#ifdef MODX86ASM_LOG_SPDLOG
        sink_ = std::make_unique<SpdlogSink>(path_);
        backend_ = std::string("spdlog ") + std::to_string(SPDLOG_VER_MAJOR) + '.' +
                   std::to_string(SPDLOG_VER_MINOR) + '.' + std::to_string(SPDLOG_VER_PATCH);
#else
        sink_ = std::make_unique<StreamSink>(path_);
        backend_ = "std::ofstream";
#endif

        write_banner(example_);

        std::error_code ec;
        const auto cwd = std::filesystem::current_path(ec);
        write_line(std::string("cwd     : ") + (ec ? std::string("?") : cwd.string()));
        write_line(std::string("log     : ") + path_);
        write_line("========================================");

        cout_tee_ = std::make_unique<TeeBuf>(std::cout.rdbuf(), sink_.get());
        cerr_tee_ = std::make_unique<TeeBuf>(std::cerr.rdbuf(), sink_.get());
        std::cout.rdbuf(cout_tee_.get());
        std::cerr.rdbuf(cerr_tee_.get());
    }

    ModX86AsmLog(const ModX86AsmLog&) = delete;
    ModX86AsmLog& operator=(const ModX86AsmLog&) = delete;

    ~ModX86AsmLog()
    {
        std::cout.flush();
        std::cerr.flush();
        if (cout_tee_)
            std::cout.rdbuf(cout_tee_->console_buffer());
        if (cerr_tee_)
            std::cerr.rdbuf(cerr_tee_->console_buffer());

        const auto elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(
            std::chrono::steady_clock::now() - started_).count();

        write_line("");
        write_line("----------------------------------------");
        write_line("finished: " + utc_timestamp());
        write_line("elapsed : " + std::to_string(elapsed) + " ms");
        sink_->flush();
    }

    const std::string& path() const { return path_; }

private:
    static std::string resolve_path(const std::string& example, const std::string& directory)
    {
        std::string base = directory;
        if (base.empty())
            base = environment_value("MODX86ASM_LOG_DIR");
        if (base.empty())
            base = "Logs";

        std::error_code ec;
        std::filesystem::create_directories(base, ec);

        return (std::filesystem::path(base) / (example + ".log")).string();
    }

    void write_banner(const std::string& example)
    {
        write_line("========================================");
        write_line("example : " + example);
        write_line("started : " + utc_timestamp());
        write_line("platform: " + platform_tag());
        write_line("backend : " + backend_);
    }

    void write_line(const std::string& line)
    {
        const std::string text = line + "\n";
        sink_->write(text);
    }

    std::string example_;
    std::string path_;
    std::string backend_;
    std::chrono::steady_clock::time_point started_;
    std::unique_ptr<Sink> sink_;
    std::unique_ptr<TeeBuf> cout_tee_;
    std::unique_ptr<TeeBuf> cerr_tee_;
};

} // namespace modx86asm

using modx86asm::ModX86AsmLog;

#endif // MODX86ASM_LOG_H
