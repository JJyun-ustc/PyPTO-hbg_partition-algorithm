#include <acl/acl.h>
#include <cinttypes>
#include <cstdio>
#include <cstdlib>

static void require(aclError code) {
    if (code != ACL_ERROR_NONE) {
        std::fprintf(stderr, "ACL error %d\n", code);
        std::exit(1);
    }
}

int main(int argc, char **argv) {
    if (argc != 2) return 2;
    int dev = std::atoi(argv[1]);
    require(aclInit(nullptr));
    require(aclrtSetDevice(dev));
    aclrtStream stream{};
    require(aclrtCreateStream(&stream));
    uint32_t cubes{}, vectors{};
    require(aclrtGetStreamResLimit(stream, ACL_RT_DEV_RES_CUBE_CORE, &cubes));
    require(aclrtGetStreamResLimit(stream, ACL_RT_DEV_RES_VECTOR_CORE, &vectors));
    std::printf("device=%d soc=%s stream.cube=%u stream.vector=%u\n", dev, aclrtGetSocName(), cubes, vectors);
    auto attr = [dev](const char *name, aclrtDevAttr key) {
        int64_t value{};
        auto rc = aclrtGetDeviceInfo(dev, key, &value);
        std::printf("attribute.%s rc=%d value=%" PRId64 "\n", name, rc, value);
    };
    attr("cube", ACL_DEV_ATTR_CUBE_CORE_NUM);
    attr("vector", ACL_DEV_ATTR_VECTOR_CORE_NUM);
    attr("aicpu", ACL_DEV_ATTR_AICPU_CORE_NUM);
    require(aclrtDestroyStream(stream));
    require(aclrtResetDevice(dev));
    require(aclFinalize());
    return 0;
}
