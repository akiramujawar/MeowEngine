//
// Created by Akira Mujawar on 24/09/26.
//

#ifndef MEOWENGINE_LINEARALLOCATOR_HPP
#define MEOWENGINE_LINEARALLOCATOR_HPP
#include <cstddef>
#include <cstdio>
#include <cstdint>

namespace MeowEngine {
    class LinearAllocator {
    public:
        LinearAllocator(std::size_t capacity) : Capacity(capacity) , Offset(0) {
            Memory = static_cast<std::byte*>(::operator new(capacity));
        }

        ~LinearAllocator() {
            ::operator delete(Memory);
        }

        void* Allocate(std::size_t size, std::size_t alignment = alignof(std::max_align_t)) {
            // current memory address - reinterpret cast -> no type safety
            std::uintptr_t currentAddress = reinterpret_cast<std::uintptr_t>(Memory + Offset);

            // calculate aligned address
            std::uintptr_t alignedAddress = (currentAddress + alignment - 1) & ~(alignment - 1);

            // calulate how much padding alignment requires
            std::size_t padding = alignedAddress - currentAddress;

            // check if we have enough memory
            if (Offset + padding + size > Capacity) {
                return nullptr;
            }

            // move past alignment padding
            Offset += padding;

            // get allocated memory
            void* result = Memory + Offset;

            // move allocator forward
            Offset += size;

            return result;
        }

        void Reset() {
            Offset = 0;
        }

        template<typename T, typename... Args>
        T* Create(Args&&... args);

    private:
        std::byte* Memory;
        std::size_t Capacity;
        std::size_t Offset;
    };
}

#endif //MEOWENGINE_LINEARALLOCATOR_HPP