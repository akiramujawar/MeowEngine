add_library(
    YamlCPP STATIC
    ${third_party_dir}/yamlcpp/src/binary.cpp
    ${third_party_dir}/yamlcpp/src/convert.cpp
    ${third_party_dir}/yamlcpp/src/depthguard.cpp
    ${third_party_dir}/yamlcpp/src/directives.cpp
    ${third_party_dir}/yamlcpp/src/emit.cpp
    ${third_party_dir}/yamlcpp/src/emitfromevents.cpp
    ${third_party_dir}/yamlcpp/src/emitter.cpp
    ${third_party_dir}/yamlcpp/src/emitterstate.cpp
    ${third_party_dir}/yamlcpp/src/emitterutils.cpp
    ${third_party_dir}/yamlcpp/src/exceptions.cpp
    ${third_party_dir}/yamlcpp/src/exp.cpp
    ${third_party_dir}/yamlcpp/src/memory.cpp
    ${third_party_dir}/yamlcpp/src/node.cpp
    ${third_party_dir}/yamlcpp/src/node_data.cpp
    ${third_party_dir}/yamlcpp/src/nodebuilder.cpp
    ${third_party_dir}/yamlcpp/src/nodeevents.cpp
    ${third_party_dir}/yamlcpp/src/null.cpp
    ${third_party_dir}/yamlcpp/src/ostream_wrapper.cpp
    ${third_party_dir}/yamlcpp/src/parse.cpp
    ${third_party_dir}/yamlcpp/src/parser.cpp
    ${third_party_dir}/yamlcpp/src/regex_yaml.cpp
    ${third_party_dir}/yamlcpp/src/scanner.cpp
    ${third_party_dir}/yamlcpp/src/scanscalar.cpp
    ${third_party_dir}/yamlcpp/src/scantag.cpp
    ${third_party_dir}/yamlcpp/src/scantoken.cpp
    ${third_party_dir}/yamlcpp/src/simplekey.cpp
    ${third_party_dir}/yamlcpp/src/singledocparser.cpp
    ${third_party_dir}/yamlcpp/src/stream.cpp
    ${third_party_dir}/yamlcpp/src/tag.cpp
)

#add_library(YamlCPP INTERFACE)

target_include_directories(YamlCPP PUBLIC ${third_party_dir}/yamlcpp/include)

target_link_libraries(MeowEngine PUBLIC YamlCPP)
